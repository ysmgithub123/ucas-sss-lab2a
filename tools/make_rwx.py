#!/usr/bin/env python3
"""把包含 .bss 的 PT_LOAD 段标记成 RWE。

原版实验靶机在 -z execstack 下 .bss 是可执行的（RWX 段）；
现代 binutils 默认只给数据段 RW，因此链接后需要把该段的 p_flags 改成 R+W+X，
让动态加载器以 PROT_EXEC 映射这一段，才能把 shellcode 放进 buf2 执行。
用法：python3 make_rwx.py target/ret2shellcode
"""
import struct
import sys

from pwn import ELF


def main():
    path = sys.argv[1]
    elf = ELF(path, checksec=False)
    bss = elf.get_section_by_name('.bss')
    bss_addr = bss.header.sh_addr

    with open(path, 'rb') as f:
        data = bytearray(f.read())

    e_phoff = struct.unpack_from('<I', data, 0x1C)[0]
    e_phentsize = struct.unpack_from('<H', data, 0x2A)[0]
    e_phnum = struct.unpack_from('<H', data, 0x2C)[0]

    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        p_type, p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_flags, p_align = \
            struct.unpack_from('<IIIIIIII', data, off)
        if p_type != 1:          # PT_LOAD
            continue
        if p_vaddr <= bss_addr < p_vaddr + p_memsz:
            print('segment %d: vaddr=%#x memsz=%#x flags=%d -> 7 (RWE)'
                  % (i, p_vaddr, p_memsz, p_flags))
            struct.pack_into('<I', data, off + 0x18, 7)
            break
    else:
        raise SystemExit('no PT_LOAD segment contains .bss')

    with open(path, 'wb') as f:
        f.write(data)


if __name__ == '__main__':
    main()

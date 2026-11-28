#!/usr/bin/env bash
# 实验 2A 靶机构建脚本（在 32 位工具链就绪的 Ubuntu 中执行）
set -e
cd "$(dirname "$0")"
mkdir -p target bin

# -mpreferred-stack-boundary=2：避免 gcc 给 main() 插入 and esp,0xfffffff0 栈对齐序言，
# 否则返回地址相对缓冲区的位置会随环境大小漂移，偏移不固定。
CFLAGS="-m32 -O0 -fno-stack-protector -fno-pic -no-pie -mpreferred-stack-boundary=2"

# ret2text：只开 NX
gcc $CFLAGS -o target/ret2text src/ret2text.c

# ret2shellcode：关闭 NX（-z execstack），再用 make_rwx.py 把含 .bss 的数据段标记为 RWE，
# 使 buf2 所在内存真正可执行（等价于原版靶机的 RWX 段）
gcc $CFLAGS -z execstack -o target/ret2shellcode src/ret2shellcode.c
python3 tools/make_rwx.py target/ret2shellcode

# ret2syscall：只开 NX；静态链接，便于在自身代码段找 pop/int 0x80 gadget。
# 静态 libc 带 __stack_chk_fail 符号会让 checksec 误报 canary，因此 strip 掉符号表。
gcc $CFLAGS -static -o target/ret2syscall src/ret2syscall.c
strip target/ret2syscall

# ret2libc1/2/3：只开 NX
gcc $CFLAGS -o target/ret2libc1 src/ret2libc1.c
gcc $CFLAGS -o target/ret2libc2 src/ret2libc2.c
gcc $CFLAGS -o target/ret2libc3 src/ret2libc3.c

echo "[*] build done:"
ls -l target
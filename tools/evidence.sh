#!/usr/bin/env bash
# 收集报告用证据：checksec、关键地址、gadget、7 个 exploit 的实际输出
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
OUT="$ROOT/evidence.txt"
: > "$OUT"

{
echo "############ 1. checksec ############"
python3 - <<'EOF'
import glob
from pwn import ELF
for f in sorted(glob.glob('target/*')) + ['ctf/level5/level5']:
    e = ELF(f, checksec=False)
    print('%-28s %s' % (f, e.checksec().replace('\n', ' | ')))
EOF

echo
echo "############ 2. arch / libc ############"
file target/ret2text target/ret2syscall ctf/level5/level5 | sed 's/, BuildID[^,]*//'
ldd --version | head -1
python3 -c "import pwnlib; print('pwntools', pwnlib.version)"
gcc --version | head -1
gdb --version | head -1

echo
echo "############ 3. 关键偏移与地址 ############"
python3 - <<'EOF'
from pwn import ELF, context
context.log_level = 'error'
for n in ['ret2text','ret2shellcode','ret2syscall','ret2libc1','ret2libc2','ret2libc3']:
    e = ELF('target/'+n, checksec=False)
    info = []
    for s in ['secure','buf2','shell','main']:
        if s in e.sym: info.append('%s=%#x' % (s, e.sym[s]))
    for s in ['system','gets','puts']:
        if e.plt.get(s): info.append('%s@plt=%#x' % (s, e.plt[s]))
    hits = [hex(x) for x in e.search(b'/bin/sh')][:1]
    if hits: info.append('/bin/sh=' + hits[0])
    print('%-14s %s' % (n, '  '.join(info)))
EOF

echo
echo "############ 4. ret2syscall 关键 gadget ############"
printf '  xor edx,edx;pop ebx;mov eax,edx;pop esi;pop edi;pop ebp;ret = 0x080512d9\n'
printf '  mov ecx,eax;mov eax,ecx;ret                                  = 0x080961a8\n'
printf '  pop eax;ret                                                  = 0x080b40ba\n'
printf '  int 0x80                                                     = 0x08049b1a\n'
printf '  .rodata "/bin/sh"                                            = 0x080b8008\n'

echo
echo "############ 5. ret2csu gadget (level5) ############"
objdump -d -M intel ctf/level5/level5 | sed -n '/<__libc_csu_init>:/,/^$/p' | head -30

echo
echo "############ 6. 漏洞函数 ############"
objdump -d -M intel ctf/level5/level5 | sed -n '/<vulnerable_function>:/,/^$/p' | head -14

echo
echo "############ 7. 7 个 exploit 实际运行结果 ############"
cd exploit
for f in exp_ret2text.py exp_ret2shellcode.py exp_ret2syscall.py exp_ret2libc1.py exp_ret2libc2.py exp_ret2libc3.py exp_level5.py; do
  echo "===== $f"
  timeout 60 python3 "$f" --demo 2>&1 | sed -n '/PWNED/,$p'
  echo
done
} >> "$OUT" 2>&1

echo "written: $OUT"

#!/usr/bin/env bash
# 演示脚本：按顺序复现 7 个利用，供录屏使用
# 用法：bash demo.sh          # 逐个演示，每步回车继续
#       bash demo.sh --auto   # 自动连续演示
cd "$(dirname "$0")" || exit 1
AUTO=0
[ "$1" = "--auto" ] && AUTO=1

step() {
  echo
  echo "=================================================================="
  echo "  $1"
  echo "=================================================================="
  if [ $AUTO -eq 0 ]; then read -r -p "按回车继续..." _; fi
}

run() {
  echo "\$ $*"
  "$@"
  echo
}

step "0. 环境与工具版本"
run bash -c 'gcc --version | head -1; gdb --version | head -1; python3 -c "import pwnlib; print(\"pwntools\", pwnlib.version)"'

step "1. checksec：6 个课堂靶机 + 中级 ROP 靶机 level5"
run bash -c 'cd target && for b in *; do echo "--- $b"; python3 -c "from pwn import ELF;print(ELF(\"$b\",checksec=False).checksec())"; done; echo "--- level5"; python3 -c "from pwn import ELF;print(ELF(\"../ctf/level5/level5\",checksec=False).checksec())"'

step "2. ret2text：覆盖返回地址为 secure()"
run python3 exploit/exp_ret2text.py --demo

step "3. ret2shellcode：shellcode 写进 bss 的 buf2 再跳过去"
run python3 exploit/exp_ret2shellcode.py --demo

step "4. ret2syscall：pop/ret 拼 execve(\"/bin/sh\",0,0) + int 0x80"
run python3 exploit/exp_ret2syscall.py --demo

step "5. ret2libc1：system@plt + rodata 里的 /bin/sh"
run python3 exploit/exp_ret2libc1.py --demo

step "6. ret2libc2：先用 gets 把 /bin/sh 写进 buf2，再 system(buf2)"
run python3 exploit/exp_ret2libc2.py --demo

step "7. ret2libc3：泄露 puts 地址算 libc 基址，再二次劫持"
run python3 exploit/exp_ret2libc3.py --demo

step "8. 中级 ROP（ret2csu）：HITCON level5"
run python3 exploit/exp_level5.py --demo

echo "演示结束。"

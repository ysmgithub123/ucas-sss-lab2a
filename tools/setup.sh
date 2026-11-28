#!/usr/bin/env bash
# 一次性安装实验 2A 所需工具链（在 Ubuntu 22.04 WSL 内以 root 执行）
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update -qq
echo "--- apt install ---"
apt-get install -y -qq \
  gcc gcc-multilib gdb python3 python3-pip python3-dev \
  file binutils patchelf libc6-dev-i386 libssl-dev libffi-dev

echo "--- pip install pwntools ---"
python3 -m pip install -q -U pwntools

echo "--- versions ---"
gcc --version | head -1
gdb --version | head -1
python3 -c 'import pwnlib; print("pwntools", pwnlib.version)'

echo "--- 32-bit compile smoke test ---"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
gcc -m32 -O0 -fno-stack-protector -fno-pic -no-pie -mpreferred-stack-boundary=2 \
    -o /tmp/smoke "$ROOT/src/ret2text.c" && file /tmp/smoke
echo SETUP_OK

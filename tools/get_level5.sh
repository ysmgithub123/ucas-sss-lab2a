#!/usr/bin/env bash
# 下载中级 ROP 题目二进制（HITCON 2016 level5，来自 ctf-wiki/ctf-challenges）
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
mkdir -p ctf/level5
cd ctf/level5 || exit 1
URL="https://raw.githubusercontent.com/ctf-wiki/ctf-challenges/master/pwn/linux/user-mode/stackoverflow/ret2__libc_csu_init/hitcon-level5/level5"
wget -q -O level5 "$URL" || curl -fsSL -o level5 "$URL"
ls -l level5
file level5
python3 -c "from pwn import ELF; e=ELF('level5', checksec=False); print(e.checksec())" 2>&1

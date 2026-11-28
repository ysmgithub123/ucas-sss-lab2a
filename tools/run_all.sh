#!/usr/bin/env bash
# 依次运行 7 个 exploit（--demo），把结果汇总到 exploit_results.txt
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
OUT="$ROOT/exploit_results.txt"
: > "$OUT"
cd exploit || exit 1
for f in exp_ret2text.py exp_ret2shellcode.py exp_ret2syscall.py exp_ret2libc1.py exp_ret2libc2.py exp_ret2libc3.py exp_level5.py; do
  {
    echo "################ $f"
    timeout 60 python3 "$f" --demo 2>&1
    echo "[exit=$?]"
    echo
  } >> "$OUT"
done
cat "$OUT"

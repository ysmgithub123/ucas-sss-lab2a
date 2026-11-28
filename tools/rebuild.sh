#!/usr/bin/env bash
# 一键重建 6 个靶机，并打印偏移、关键地址、gadget 与 checksec
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
bash build.sh >/dev/null 2>&1

echo "=== offsets (main) ==="
for b in ret2text ret2shellcode ret2syscall ret2libc1 ret2libc2 ret2libc3; do
  printf '%-14s ' "$b"
  objdump -d -M intel target/$b | sed -n '/<main>:/,/^$/p' | grep -E '\[ebp-0x[0-9a-f]+\]|sub +esp,0x' | tr '\n' ' '
  echo
done

echo "=== key addresses ==="
python3 - <<'EOF'
from pwn import ELF, context
context.log_level = 'error'
for n in ['ret2text','ret2shellcode','ret2syscall','ret2libc1','ret2libc2','ret2libc3']:
    e = ELF('target/'+n, checksec=False)
    parts = []
    for s in ['system','gets','puts']:
        if e.plt.get(s): parts.append('%s@plt=%#x' % (s, e.plt[s]))
    for s in ['secure','buf2','shell','main']:
        try: parts.append('%s=%#x' % (s, e.sym[s]))
        except KeyError: pass
    hits = [hex(x) for x in e.search(b'/bin/sh')]
    if hits: parts.append('/bin/sh=' + hits[0])
    print('%-14s %s' % (n, ' '.join(parts)))
EOF

echo "=== checksec ==="
python3 - <<'EOF'
import glob
from pwn import ELF
for f in sorted(glob.glob('target/*')):
    e = ELF(f, checksec=False)
    print('%-14s %s' % (f.split('/')[-1], e.checksec().replace('\n', ' | ')))
EOF

# 实验 2A：基于栈溢出的 ROP 利用

## 目录结构

```
src/        6 个课堂靶机的 C 源码（ret2text / ret2shellcode / ret2syscall / ret2libc1~3）
target/     编译产物
exploit/    7 个 pwntools 利用脚本（6 个课堂用例 + 中级 ROP ret2csu）
ctf/level5/ 中级 ROP 题目原始二进制（HITCON 2016 level5，取自 ctf-wiki/ctf-challenges）
tools/      构建、取证、录制辅助脚本
docs/       checksec、gadget、运行结果等取证输出
build.sh    一键编译 6 个靶机
demo.sh     演示脚本（录屏用）
```

## 环境准备（WSL2 + Ubuntu 22.04）

```bash
bash tools/setup.sh          # 安装 gcc-multilib / gdb / pwntools
```

## 构建靶机

```bash
bash build.sh                # 生成 target/ret2text 等 6 个可执行文件
```

编译参数为：

```bash
gcc -m32 -O0 -fno-stack-protector -fno-pic -no-pie \
    -mpreferred-stack-boundary=2 -o target/xxx src/xxx.c
```

其中 `-mpreferred-stack-boundary=2` 用于去掉 gcc 给 `main()` 插入的栈对齐序言
（`and esp,0xfffffff0` / `lea esp,[ecx-4]`），否则返回地址相对缓冲区的位置会随环境大小漂移。
`ret2shellcode` 在链接后还会执行 `tools/make_rwx.py`，把含 `.bss` 的 PT_LOAD 段标记为 RWE，
使 `buf2` 真正可执行；`ret2syscall` 采用静态链接并 strip。

## 运行

```bash
cd exploit
python3 exp_ret2text.py          # 交互式拿 shell
python3 exp_ret2text.py --demo   # 自动验证，打印 PWNED 与 id
```

7 个脚本：`exp_ret2text.py`、`exp_ret2shellcode.py`、`exp_ret2syscall.py`、
`exp_ret2libc1.py`、`exp_ret2libc2.py`、`exp_ret2libc3.py`、`exp_level5.py`。

## 演示

```bash
bash demo.sh          # 逐步演示，回车继续
bash demo.sh --auto   # 连续演示
```

## 说明

- 6 个靶机按题目描述还原（`gets` 溢出、`secure()` 中 `system("/bin/sh")`、`buf2` 在 `.bss`、
  `"/bin/sh"` 在 `.rodata` 等），checksec 与题目要求一致。
- 偏移统一为 104 字节（`ebp - s = 0x64`，再加 4 字节 saved ebp）。

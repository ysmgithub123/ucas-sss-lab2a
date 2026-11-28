/* ret2syscall: 无 system()，只有 .rodata 里的 /bin/sh；用 int 0x80 执行 execve */
#include <stdio.h>

char *gets(char *s);

char *shell = "/bin/sh";

int main(void)
{
    char s[100];
    gets(s);
    return 0;
}
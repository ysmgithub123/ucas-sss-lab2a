/* ret2libc1: secure() 里有 system() 但参数不是 /bin/sh；.rodata 里存在 /bin/sh */
#include <stdio.h>
#include <stdlib.h>

char *gets(char *s);

char *shell = "/bin/sh";

void secure(void)
{
    system("ls");
}

int main(void)
{
    char s[100];
    gets(s);
    return 0;
}
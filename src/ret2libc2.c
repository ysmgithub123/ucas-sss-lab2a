/* ret2libc2: 二进制内没有 /bin/sh，用 gets() 把 /bin/sh 写进 buf2 再调用 system() */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

char *gets(char *s);

char buf2[100];

void secure(void)
{
    system("ls");
}

int main(void)
{
    char s[100];
    gets(s);
    strncpy(buf2, s, 100);
    return 0;
}
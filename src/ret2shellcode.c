/* ret2shellcode: NX 关闭，buf2 位于可写可执行的 .bss，用 strncpy 搬 shellcode */
#include <stdio.h>
#include <string.h>

char *gets(char *s);

char buf2[100];

int main(void)
{
    char s[100];
    gets(s);
    strncpy(buf2, s, 100);
    return 0;
}
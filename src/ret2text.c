/* ret2text: 栈溢出 + 代码段复用（secure() 内已有 system("/bin/sh")） */
#include <stdio.h>
#include <stdlib.h>

char *gets(char *s); /* glibc 2.16+ 不再声明 gets，手动声明 */

void secure(void)
{
    system("/bin/sh");
}

int main(void)
{
    char s[100];
    gets(s);
    return 0;
}
/* ret2libc3: 没有 system()，也没有 /bin/sh；先用 puts 泄露 libc 地址，再二次劫持 */
#include <stdio.h>

char *gets(char *s);

int main(void)
{
    char s[100];
    gets(s);
    puts(s);
    return 0;
}
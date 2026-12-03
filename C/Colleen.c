#include <stdio.h>

/* outside comment */
void printAll(char *str)
{
	printf(str, str, 10, 9, 34);
}

int main (void)
{
	/* inside comment */
	char *str = "#include <stdio.h>%2$c%2$c/* outside comment */%2$cvoid printAll(char *str)%2$c{%2$c%3$cprintf(str, str, 10, 9, 34);%2$c}%2$c%2$cint main (void)%2$c{%2$c%3$c/* inside comment */%2$c%3$cchar *str = %4$c%1$s%4$c;%2$c%3$cprintAll(str);%2$c%3$creturn(0);%2$c}%2$c";
	printAll(str);
	return(0);
}

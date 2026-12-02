#include <stdio.h>

/* outside comment */
void printAll(char *str)
{
	printf(str, 10, 10, 10, 10, 10, 9, 10, 10, 10, 10, 10, 9, 10, 9, 34, str, 34, 10, 9, 10, 9, 10, 10);
}

int main (void)
{
	/* inside comment */
	char *str = "#include <stdio.h>%c%c/* outside comment */%cvoid printAll(char *str)%c{%c%cprintf(str, 10, 10, 10, 10, 10, 9, 10, 10, 10, 10, 10, 9, 10, 9, 34, str, 34, 10, 9, 10, 9, 10, 10);%c}%c%cint main (void)%c{%c%c/* inside comment */%c%cchar *str = %c%s%c;%c%cprintAll(str);%c%creturn(0);%c}%c";
	printAll(str);
	return(0);
}

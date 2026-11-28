#include <stdio.h>

//outside comment
void print42(void)
{
	printf("42");
}

int main (void)
{
	//main comment
	char *str = "#include <stdio.h>%c%c//outside comment%cvoid print42(void)%c{%c%cprintf(%c42%c);%c}%c%cint main (void)%c{%c%c//main comment%c%cchar *str = %c%s%c;%c%cprintf(str, 10, 10, 10, 10, 10, 9, 34, 34, 10, 10, 10, 10, 10, 9, 10, 9, 34, str, 34, 10, 9, 10, 9, 10, 10);%c%creturn(0);%c}%c";
	printf(str, 10, 10, 10, 10, 10, 9, 34, 34, 10, 10, 10, 10, 10, 9, 10, 9, 34, str, 34, 10, 9, 10, 9, 10, 10);
	return(0);
}

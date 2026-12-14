#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main (void)
{
	int i = 5;

	if (strstr(__FILE__, "Sully_") != NULL)
		i--;
	if (i < 0) return (0);
	char filename[20];
	sprintf(filename, "Sully_%d.c", i);
	FILE *file = fopen(filename, "w");
	if (file == NULL)
		return (1);
	char *fullcode = "#include <stdio.h>%1$c#include <stdlib.h>%1$c#include <string.h>%1$c%1$cint main (void)%1$c{%1$c%2$cint i = %3$d;%1$c%1$c%2$cif (strstr(__FILE__, %4$cSully_%4$c) != NULL)%1$c%2$c%2$ci--;%1$c%2$cif (i < 0) return (0);%1$c%2$cchar filename[20];%1$c%2$csprintf(filename, %4$cSully_%%d.c%4$c, i);%1$c%2$cFILE *file = fopen(filename, %4$cw%4$c);%1$c%2$cif (file == NULL)%1$c%2$c%2$creturn (1);%1$c%2$cchar *fullcode = %4$c%5$s%4$c;%1$c%2$cfprintf(file, fullcode, 10, 9, i, 34, fullcode);%1$c%2$cfclose(file);%1$c%2$cchar command[100];%1$c%2$csprintf(command, %4$ccc -Wall -Werror -Wextra Sully_%%1$d.c -o Sully_%%1$d && ./Sully_%%1$d%4$c, i);%1$c%2$cint errNum = system(command);%1$c%2$cif (errNum != 0)%1$c%2$c%2$creturn (1);%1$c%2$creturn (0);%1$c}%1$c";
	fprintf(file, fullcode, 10, 9, i, 34, fullcode);
	fclose(file);
	char command[100];
	sprintf(command, "cc -Wall -Werror -Wextra Sully_%1$d.c -o Sully_%1$d && ./Sully_%1$d", i);
	int errNum = system(command);
	if (errNum != 0)
		return (1);
	return (0);
}

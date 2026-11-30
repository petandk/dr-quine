#include <stdio.h>
#include <stdlib.h>

int	main (void)
{
	int	i = 5;
	i--;
	if (i < 0) return (0);
	char	filename[20];
	sprintf(filename, "Sully_%d.c", i);
	FILE	*file = fopen(filename, "w");
	if (file == NULL)
		return (1);
	char	*fullcode = "#include <stdio.h>%c#include <stdlib.h>%c%cint%cmain (void)%c{%c%cint i = %d;%c%ci--;%c%cif (i < 0) return (0);%c%cchar%cfilename[20];%c%csprintf(filename, %cSully_%%d.c%c, i);%c%cFILE%c*file = fopen(filename, %cw%c);%c%cif (file == NULL)%c%c%creturn (1);%c%cchar%c*fullcode = %c%s%c;%c%cfprintf(file, fullcode, 10, 10, 10, 9, 10, 10, 9,i , 10, 9, 10, 9, 10, 9, 9, 10, 9, 34, 34, 10, 9, 9, 34, 34, 10, 9, 10, 9, 9, 10, 9, 9, 34, fullcode, 34, 10, 9, 10, 9, 10, 9, 9, 10, 9, 34, 34, 10, 9, 9, 10, 9, 10, 9, 9, 10, 9, 10);%c%cfclose(file);%c%cchar%ccommand[100];%c%csprintf(command, %ccc -Wall -Werror -Wextra Sully_%%d.c -o Sully_%%d && ./Sully_%%d%c, i, i, i);%c%cint%cerrNum = system(command);%c%cif (errNum != 0)%c%c%creturn (errNum);%c%creturn (0);%c}";
	fprintf(file, fullcode, 10, 10, 10, 9, 10, 10, 9,i , 10, 9, 10, 9, 10, 9, 9, 10, 9, 34, 34, 10, 9, 9, 34, 34, 10, 9, 10, 9, 9, 10, 9, 9, 34, fullcode, 34, 10, 9, 10, 9, 10, 9, 9, 10, 9, 34, 34, 10, 9, 9, 10, 9, 10, 9, 9, 10, 9, 10);
	fclose(file);
	char	command[100];
	sprintf(command, "cc -Wall -Werror -Wextra Sully_%d.c -o Sully_%d && ./Sully_%d", i, i, i);
	int	errNum = system(command);
	if (errNum != 0)
		return (errNum);
	return (0);
}
#include <stdio.h>

#define FILENAME "Grace_kid.c"
#define CODE "#include <stdio.h>%c%c#define FILENAME %cGrace_kid.c%c%c#define CODE %c%s%c%c#define CLONE() int main(void) {FILE *file = fopen(FILENAME, %cw%c); if (!file) return(1); fprintf(file, CODE, 10,10, 34, 34, 10, 34, CODE, 34, 10, 34, 34, 10, 10, 10); fclose(file); return(0);}%c/* now we run the magic */%cCLONE()%c"
#define CLONE() int main(void) {FILE *file = fopen(FILENAME, "w"); if (!file) return(1); fprintf(file, CODE, 10,10, 34, 34, 10, 34, CODE, 34, 10, 34, 34, 10, 10, 10); fclose(file); return(0);}
/* now we run the magic */
CLONE()

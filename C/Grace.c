#include <stdio.h>

#define FILENAME "Grace_kid.c"
#define CODE "#include <stdio.h>%2$c%2$c#define FILENAME %3$cGrace_kid.c%3$c%2$c#define CODE %3$c%1$s%3$c%2$c#define CLONE() int main(void) {FILE *file = fopen(FILENAME, %3$cw%3$c); if (!file) return(1); fprintf(file, CODE, CODE, 10, 34); fclose(file); return(0);}%2$c/* now we run the magic */%2$cCLONE()%2$c"
#define CLONE() int main(void) {FILE *file = fopen(FILENAME, "w"); if (!file) return(1); fprintf(file, CODE, CODE, 10, 34); fclose(file); return(0);}
/* now we run the magic */
CLONE()

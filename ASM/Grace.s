extern fprintf
extern fopen
extern fclose
global main

%define FILENAME "Grace_kid.s"
%define CODE "extern fprintf%1$cextern fopen%1$cextern fclose%1$cglobal main%1$c%1$c%%define FILENAME %2$cGrace_kid.s%2$c%1$c%%define CODE %2$c%3$s%2$c%1$c%%macro CLONE 0%1$c%1$csection .rodata%1$ccode_str: db CODE, 0%1$cfilename: db FILENAME, 0%1$cfilemode: db %2$cw%2$c, 0%1$c%1$csection .text%1$cmain:%1$center 8, 0%1$cpush rbx%1$clea rdi, [rel filename]%1$clea rsi, [rel filemode]%1$ccall fopen wrt ..plt%1$ctest rax, rax%1$cjz .error%1$cmov rbx, rax%1$cmov rdi, rbx%1$clea rsi, [rel code_str]%1$cmov rdx, 10%1$cmov rcx, 34%1$clea r8, [rel code_str]%1$cxor eax, eax%1$ccall fprintf wrt ..plt%1$cmov rdi, rbx%1$ccall fclose wrt ..plt%1$cxor eax, eax%1$cpop rbx%1$cleave%1$cret%1$c%1$c.error:%1$cpop rbx%1$cmov eax, 1%1$cleave%1$cret%1$c%1$c%%endmacro%1$c; now we run the magic%1$cCLONE%1$c"
%macro CLONE 0

section .rodata
code_str: db CODE, 0
filename: db FILENAME, 0
filemode: db "w", 0

section .text
main:
enter 8, 0
push rbx
lea rdi, [rel filename]
lea rsi, [rel filemode]
call fopen wrt ..plt
test rax, rax
jz .error
mov rbx, rax
mov rdi, rbx
lea rsi, [rel code_str]
mov rdx, 10
mov rcx, 34
lea r8, [rel code_str]
xor eax, eax
call fprintf wrt ..plt
mov rdi, rbx
call fclose wrt ..plt
xor eax, eax
pop rbx
leave
ret

.error:
pop rbx
mov eax, 1
leave
ret

%endmacro
; now we run the magic
CLONE

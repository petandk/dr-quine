extern fprintf
extern sprintf
extern fopen
extern fclose
extern system
extern strstr
global main

%define CODE "extern fprintf%1$cextern sprintf%1$cextern fopen%1$cextern fclose%1$cextern system%1$cextern strstr%1$cglobal main%1$c%1$c%%define CODE %3$c%4$s%3$c%1$c%%define I %2$d%1$c%%define COMMAND %3$cnasm -f elf64 Sully_%%1$d.s -o Sully_%%1$d.o && gcc Sully_%%1$d.o -o Sully_%%1$d && rm -f Sully_%%1$d.o && ./Sully_%%1$d%3$c%1$c%1$csection .bss%1$cfilename: resb 20%1$ccommand: resb 200%1$c%1$csection .rodata%1$ccode_str: db CODE, 0%1$cfileformat: db %3$cSully_%%d.s%3$c, 0%1$cfilemode: db %3$cw%3$c, 0%1$ccommandformat: db COMMAND, 0%1$csrcname: db __?FILE?__, 0%1$cchildprefix: db %3$cSully_%3$c, 0%1$c%1$csection .text%1$cmain:%1$center 0, 0%1$cpush rbx%1$cpush r12%1$clea rdi, [rel srcname]%1$clea rsi, [rel childprefix]%1$ccall strstr wrt ..plt%1$cmov r12, I%1$ctest rax, rax%1$cjz .keep%1$cdec r12%1$c.keep:%1$ctest r12, r12%1$cjs .done%1$clea rdi, [rel filename]%1$clea rsi, [rel fileformat]%1$cmov rdx, r12%1$cxor eax, eax%1$ccall sprintf wrt ..plt%1$clea rdi, [rel filename]%1$clea rsi, [rel filemode]%1$ccall fopen wrt ..plt%1$ctest rax, rax%1$cjz .error%1$cmov rbx, rax%1$cmov rdi, rbx%1$clea rsi, [rel code_str]%1$cmov rdx, 10%1$cmov rcx, r12%1$cmov r8, 34%1$clea r9, [rel code_str]%1$cxor eax, eax%1$ccall fprintf wrt ..plt%1$cmov rdi, rbx%1$ccall fclose wrt ..plt%1$clea rdi, [rel command]%1$clea rsi, [rel commandformat]%1$cmov rdx, r12%1$cxor eax, eax%1$ccall sprintf wrt ..plt%1$clea rdi, [rel command]%1$ccall system wrt ..plt%1$ctest eax, eax%1$cjnz .error%1$c%1$c.done:%1$cxor eax, eax%1$cjmp .exit%1$c%1$c.error:%1$cmov eax, 1%1$c%1$c.exit:%1$cpop r12%1$cpop rbx%1$cleave%1$cret%1$c"
%define I 5
%define COMMAND "nasm -f elf64 Sully_%1$d.s -o Sully_%1$d.o && gcc Sully_%1$d.o -o Sully_%1$d && rm -f Sully_%1$d.o && ./Sully_%1$d"

section .bss
filename: resb 20
command: resb 200

section .rodata
code_str: db CODE, 0
fileformat: db "Sully_%d.s", 0
filemode: db "w", 0
commandformat: db COMMAND, 0
srcname: db __?FILE?__, 0
childprefix: db "Sully_", 0

section .text
main:
enter 0, 0
push rbx
push r12
lea rdi, [rel srcname]
lea rsi, [rel childprefix]
call strstr wrt ..plt
mov r12, I
test rax, rax
jz .keep
dec r12
.keep:
test r12, r12
js .done
lea rdi, [rel filename]
lea rsi, [rel fileformat]
mov rdx, r12
xor eax, eax
call sprintf wrt ..plt
lea rdi, [rel filename]
lea rsi, [rel filemode]
call fopen wrt ..plt
test rax, rax
jz .error
mov rbx, rax
mov rdi, rbx
lea rsi, [rel code_str]
mov rdx, 10
mov rcx, r12
mov r8, 34
lea r9, [rel code_str]
xor eax, eax
call fprintf wrt ..plt
mov rdi, rbx
call fclose wrt ..plt
lea rdi, [rel command]
lea rsi, [rel commandformat]
mov rdx, r12
xor eax, eax
call sprintf wrt ..plt
lea rdi, [rel command]
call system wrt ..plt
test eax, eax
jnz .error

.done:
xor eax, eax
jmp .exit

.error:
mov eax, 1

.exit:
pop r12
pop rbx
leave
ret

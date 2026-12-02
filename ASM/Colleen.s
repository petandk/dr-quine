; outside comment

NL equ 10
QT equ 34

extern printf

section .rodata
code_str: db "; outside comment%1$c%1$cNL equ 10%1$cQT equ 34%1$c%1$cextern printf%1$c%1$csection .rodata%1$ccode_str: db %2$c%3$s%2$c, 0%1$c%1$csection .text%1$cglobal main%1$c%1$cmain:%1$c; inside comment%1$center 0, 0%1$ccall printAll%1$cleave%1$cxor eax, eax%1$cret%1$c%1$cprintAll:%1$center 0, 0%1$clea rdi, [rel code_str]%1$cmov rsi, NL%1$cmov rdx, QT%1$clea rcx, [rel code_str]%1$cxor eax, eax%1$ccall printf wrt ..plt%1$cleave%1$cret%1$c", 0

section .text
global main

main:
; inside comment
enter 0, 0
call printAll
leave
xor eax, eax
ret

printAll:
enter 0, 0
lea rdi, [rel code_str]
mov rsi, NL
mov rdx, QT
lea rcx, [rel code_str]
xor eax, eax
call printf wrt ..plt
leave
ret

# dr-quine

A **quine** is a program that prints its own source code without reading it.
This project contains three quines, each written in C and in x86-64 assembly (NASM),
plus a Rust version as the bonus.

| Program     | What it does |
|-------------|--------------|
| **Colleen** | Prints its own source code to standard output. |
| **Grace**   | Writes its own source code to a file named `Grace_kid.<ext>`. |
| **Sully**   | Writes a copy of itself, `Sully_X.<ext>`, then compiles and runs that copy. The original writes `Sully_5` (an exact copy); every copy lowers the integer by one before writing the next. Stops after `Sully_0`. |

![The three C quines running: Colleen, Grace and Sully](assets/dr-quine-c.gif)

## Project layout

```
.
├── C/          Colleen.c, Grace.c, Sully.c
├── ASM/        Colleen.s, Grace.s, Sully.s   (NASM, x86-64 Linux, linked with gcc)
├── RUST/       bonus: Colleen.rs, Grace.rs, Sully.rs
├── tests/      shell scripts that check each program against the subject
├── dr-quine.pdf                   the subject
├── dr-quine-asm-explained.html    line-by-line explanation of the ASM quines
└── dr-quine-rust-explained.html   line-by-line explanation of the Rust quines
```

## Requirements

- `cc` (C)
- `nasm` and `gcc` (ASM)
- `rustc` (bonus)
- A POSIX `sh`, `awk`, `sed`, `grep` and `diff` (tests)

## Usage

Run `make help` to see every rule:

![make help output](assets/make-help.svg)

<details>
<summary>Plain text version</summary>

```
  dr-quine - project rules

  Project
    make all      build every program
    make clean    remove generated files (bonus too)
    make fclean   clean + remove binaries (bonus too)
    make re       fclean + all (bonus untouched)
    make help     show this menu

  Bonus (Rust)
    make bonus         build every bonus program
    make bonus-clean   remove bonus generated files
    make bonus-fclean  bonus-clean + remove bonus binaries
    make bonus-re      bonus-fclean + bonus

  Tests
    make test       run every test
    make bonus-test run every bonus test

  One program / one language (<lang> = C, ASM or RUST)
    make -C <lang> Colleen       build Colleen
    make -C <lang> test-colleen  test Colleen only
    make -C <lang> test-grace    test Grace only
    make -C <lang> test-sully    test Sully only
```

</details>

## Trying it by hand

```sh
cd C && make

./Colleen > out.c && diff Colleen.c out.c   # no output: identical

./Grace && diff Grace.c Grace_kid.c         # no output: identical

./Sully && ls Sully_*                       # Sully_0.c ... Sully_5.c and their binaries
diff Sully.c Sully_0.c                      # only the value of i differs
```

The Sully count used in the correction (only the executable, in an empty folder):

```sh
mkdir -p tmp; cp Sully tmp/; cd tmp/; ./Sully ; ls -al | grep Sully | wc -l   # 13
```

The same commands work in `ASM/` and `RUST/`, with `.s` or `.rs` instead of `.c`.

## What the tests check

Each script in [tests/](tests/) takes the language as its argument
(`sh tests/testColleen.sh C`) and prints a ✔ or ✘ per check, then `OK` or `KO`.

- **Colleen**: the output is identical to the source; there is a `main` (or entry
  point) plus another function that it calls; there is a comment inside `main` and
  another outside it.
- **Grace**: `Grace_kid` is identical to the source; there are exactly 3 macros
  (`#define`, NASM `%define`/`%macro`, or `macro_rules!`), exactly one comment, no
  declared function, and the program runs by calling a macro.
- **Sully**: the source starts at 5; `Sully_5` to `Sully_0` are generated, `Sully_5`
  is identical to the source, and there is no `Sully_-1`; each file differs from the
  next only by the integer; and run alone in an empty folder, it leaves exactly 13
  `Sully` files.

## How it works (in short)

Every quine here keeps a copy of its own code in a string. That string is used as a
format string and is printed with **itself** as an argument, so the string appears
twice in the output: once as code and once as data. Characters that cannot be written
literally inside the string (newline, tab, double quote) are passed as numbers
(`10`, `9`, `34`) and printed with `%c`. Positional arguments such as `%1$s` and
`%2$c` let the same argument be used many times.

Rust works the same way with its own format syntax. `{:?}` prints a string the way
it is written in code, with its quotes and `\n`/`\"` escapes, so no character codes
are needed; a real `{` or `}` inside the format is written `{{` or `}}`; and `{1}`
picks an argument by its position, like `%2$d`.

Sully has one more problem: its files must be identical except for the integer, yet
the original must keep 5 (so it writes `Sully_5`) while every copy lowers it. Each
program tells the two apart by its own source file name, which the compiler bakes in:
`__FILE__` in C, `__?FILE?__` in NASM and `file!()` in Rust. Only the copies are
built from a file named `Sully_X.<ext>`, so a program lowers the integer only when its
name contains `Sully_` (`strstr` in C and NASM, `.contains` in Rust). That works
whatever path the original was built from: `Sully.c` in place, as the Makefiles do,
or `../Sully.c`, as in the subject's example.

For a line-by-line walk-through, open one of these in a browser:

- [dr-quine-asm-explained.html](dr-quine-asm-explained.html): the assembly versions
- [dr-quine-rust-explained.html](dr-quine-rust-explained.html): the Rust versions

## ASM cheatsheet

Everything below is x86-64 Linux, NASM syntax, System V calling convention: what you
need to call libc from assembly, as the quines here do.

### Registers

| Register | Role in a call | Saved by | Notes |
|----------|----------------|----------|-------|
| `rdi` | 1st argument | caller | |
| `rsi` | 2nd argument | caller | |
| `rdx` | 3rd argument | caller | |
| `rcx` | 4th argument | caller | |
| `r8`  | 5th argument | caller | |
| `r9`  | 6th argument | caller | 7th argument and later go on the stack |
| `rax` | return value | caller | before a variadic call (`printf`...), `al` = number of vector registers used, so `xor eax, eax` |
| `r10`, `r11` | scratch | caller | |
| `rbx` | free to use | **callee** | push it before use, pop it before `ret` |
| `r12`–`r15` | free to use | **callee** | same as `rbx`; good for values that must survive a `call` |
| `rbp` | frame base | **callee** | set by `enter`, restored by `leave` |
| `rsp` | stack top | **callee** | must be 16-byte aligned right before a `call` |

**Why `rbx`, `r12`–`r15` keep their value across a `call`:** the calling convention
says any function you call (`printf`, `fopen`...) must give these registers back
exactly as it found them. If it wants to use one, it pushes it first and pops it
before returning. So they are the place to keep data you need after a call, like the
`FILE *` that `fopen` returns (kept in `rbx` until `fclose`) or Sully's counter (kept
in `r12`).

The other side of the deal: your own function must do the same for *its* caller. That
is why `main` does `push rbx` at the start and `pop rbx` before `ret`.

The caller-saved registers (`rax`, `rcx`, `rdx`, `rsi`, `rdi`, `r8`–`r11`) have no such
promise: any `call` may overwrite them, so never expect their value to survive one.

### Register sizes

| 64-bit | 32-bit | 16-bit | 8-bit |
|--------|--------|--------|-------|
| `rax` | `eax` | `ax` | `al` |
| `rbx` | `ebx` | `bx` | `bl` |
| `rcx` | `ecx` | `cx` | `cl` |
| `rdx` | `edx` | `dx` | `dl` |
| `rsi` | `esi` | `si` | `sil` |
| `rdi` | `edi` | `di` | `dil` |
| `rbp` | `ebp` | `bp` | `bpl` |
| `rsp` | `esp` | `sp` | `spl` |
| `r8`–`r15` | `r8d`–`r15d` | `r8w`–`r15w` | `r8b`–`r15b` |

Writing a 32-bit register clears the upper half of the 64-bit one: `xor eax, eax`
sets all of `rax` to 0, in a shorter instruction than `xor rax, rax`.

### Instructions

| Instruction | Effect | Example |
|-------------|--------|---------|
| `mov dst, src` | `dst = src` | `mov rdx, 10` |
| `lea dst, [addr]` | `dst = address` (does not read memory) | `lea rdi, [rel code_str]` |
| `xor a, a` | `a = 0` | `xor eax, eax` |
| `push reg` | `rsp -= 8`, store `reg` on the stack | `push rbx` |
| `pop reg` | load `reg` from the stack, `rsp += 8` | `pop rbx` |
| `call f` | push the return address, jump to `f` | `call printAll` |
| `ret` | pop the return address, jump to it | `ret` |
| `enter n, 0` | `push rbp` / `mov rbp, rsp` / `sub rsp, n` | `enter 0, 0` |
| `leave` | `mov rsp, rbp` / `pop rbp` | `leave` |
| `test a, b` | set flags from `a & b` (result discarded) | `test rax, rax` |
| `jz label` | jump if the last result was 0 | `jz .error` (NULL pointer) |
| `jnz label` | jump if it was not 0 | `jnz .error` (non-zero exit code) |
| `js label` | jump if it was negative | `js .done` |
| `jmp label` | jump always | `jmp .exit` |

### Stack alignment

`rsp` must be a multiple of 16 right before every `call`. On entry to a function it is
off by 8 (the `call` pushed the return address), and `enter` pushes `rbp`, which fixes
it. After that, every `push` changes the alignment by 8:

| Pushes after `enter 0, 0` | Aligned? | Fix |
|---------------------------|----------|-----|
| 0 | yes | |
| 1 (e.g. `push rbx`) | no | use `enter 8, 0` |
| 2 (e.g. `push rbx` + `push r12`) | yes | |

### NASM directives

| Directive | Meaning | Example |
|-----------|---------|---------|
| `section .text` | code | |
| `section .rodata` | read-only data (strings) | `code_str: db CODE, 0` |
| `section .bss` | zeroed buffers, not stored in the file | `filename: resb 20` |
| `global name` | export a symbol (the linker needs `main`) | `global main` |
| `extern name` | use a symbol from another file (libc) | `extern printf` |
| `db` | define bytes; end C strings with `, 0` | `db "w", 0` |
| `resb n` | reserve `n` bytes | `resb 100` |
| `NAME equ value` | named constant | `NL equ 10` |
| `%define NAME value` | text macro | `%define I 5` |
| `%macro NAME nargs` / `%endmacro` | multi-line macro | `%macro CLONE 0` |
| `[rel label]` | RIP-relative address (needed for a PIE binary) | `lea rdi, [rel filename]` |
| `call f wrt ..plt` | call a libc function through the PLT (needed for PIE) | `call printf wrt ..plt` |
| `.label` | local label, belongs to the label above it | `.error:` |
| `; text` | comment | `; inside comment` |

### libc functions used

| Function | `rdi` | `rsi` | `rdx`, `rcx`, `r8`, `r9` | Returns in `rax` |
|----------|-------|-------|---------------------------|------------------|
| `printf(fmt, ...)` | format | 1st value | next values | characters printed |
| `fprintf(file, fmt, ...)` | `FILE *` | format | values | characters printed |
| `sprintf(buf, fmt, ...)` | buffer | format | values | characters written |
| `fopen(path, mode)` | path | mode (`"w"`) | | `FILE *`, or 0 on error |
| `fclose(file)` | `FILE *` | | | 0 on success |
| `system(cmd)` | command | | | exit status, 0 on success |

The variadic ones (`printf`, `fprintf`, `sprintf`) also need `xor eax, eax` just
before the `call`.

### printf format tricks

| Format | Prints | Used for |
|--------|--------|----------|
| `%s` | a string | the code string itself |
| `%c` with `10` | newline | strings cannot hold a real newline |
| `%c` with `9` | tab | |
| `%c` with `34` | `"` | a quote would end the string |
| `%d` | an integer | Sully's counter |
| `%%` | a literal `%` | `%%define` in the string prints `%define` |
| `%1$s`, `%2$c`... | argument number 1, 2... | reuse the same argument many times |

### Calling a function: template

```nasm
lea rdi, [rel fmt]      ; 1st argument: format string
mov rsi, 42             ; 2nd argument
xor eax, eax            ; variadic: no vector registers used
call printf wrt ..plt   ; result in rax; rdi, rsi, rdx, rcx, r8-r11 now unknown
```

### Build

```sh
nasm -f elf64 Colleen.s -o Colleen.o   # assemble
gcc Colleen.o -o Colleen               # link with libc (gcc provides _start, which calls main)
```

### References

- [System V ABI (OSDev wiki)](https://wiki.osdev.org/System_V_ABI): registers and calling convention
- [x64 cheat sheet (Brown CS033)](https://cs.brown.edu/courses/cs033/docs/guides/x64_cheatsheet.pdf): registers and instructions
- [Linux x86-64 system call table](https://blog.rchapman.org/posts/Linux_System_Call_Table_for_x86_64/): not used here, nice to have

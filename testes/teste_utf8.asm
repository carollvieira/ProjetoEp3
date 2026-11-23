
global _start

%define TESTE
%include "../tarefa3-Grupo20.asm"

section .text

_start:
    ;teste da letra A
    push qword 0x41
    push qword 0
    call decodifica_utf8
    add rsp, 16

    ;confere se retornou 0x41
    cmp rax, 0x41
    jne .erro

    ;teste passou
    mov rdi, 0
    jmp .fim

.erro:
    mov rdi, 1

.fim:
    mov rax, SYS_EXIT
    syscall

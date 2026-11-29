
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
    ; teste da letra c com cedilha (C3 A7)
    push qword 0xC3
    push qword 0
    call decodifica_utf8
    add rsp, 16

    ; confere se o resultado foi E7
    cmp rax, 0xE7
    jne .erro

    ; teste do caractere japones A (E3 81 82)
    push qword 0xE3
    push qword 0
    call decodifica_utf8
    add rsp, 16

    ; confere se retornou 0x3042
    cmp rax, 0x3042
    jne .erro
   ; teste do emoji (F0 9F 98 8E)
    push qword 0xF0
    push qword 0
    call decodifica_utf8
    add rsp, 16

    ; confere se retornou 0x1F60E
    cmp rax, 0x1F60E
    jne .erro


    ;teste passou
    mov rdi, 0
    jmp .fim

.erro:
    mov rdi, 1

.fim:
    mov rax, SYS_EXIT
    syscall

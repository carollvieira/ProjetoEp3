
; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    msg_erro_abertura db "Erro ao abrir o arquivo", 10, 0

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

_start:
    ; TODO: solicitar e ler nome do arquivo de entrada
    ; TODO: solicitar e ler nome do arquivo de saída

push qword 0
push nome_entrada
call abre_arquivo
add rsp, 16

cmp rax, 0
jl erro_abertura
mov [descr_entrada], rax

push 577
push nome_saida
call abre_arquivo
add rsp, 16

cmp rax, 0
jl erro_abertura_saida
mov [descr_saida], rax

    ; TODO: loop de leitura byte a byte
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; TODO: fechar os arquivos e encerrar com sys_exit
    jmp fim_programa

    erro_abertura:
        push msg_erro_abertura
        call escreve_string
        add rsp, 8
        mov rax, 60
        mov rdi, 1
        syscall

    erro_abertura_saida:
        push qword [descr_entrada]
        call fecha_arquivo
        add rsp, 8
        jmp erro_abertura

; ========================================
; PESSOA 2 - MANIPULACAO DE ARQUIVOS
; ========================================
; ----------------------------------------
; abre_arquivo(nome, modo)
; abre um arquivo usando a syscall open(2)
;
; Parametros:
;   nome: endereco da string com o nome do arquivo
;   modo: 0 para leitura, 577 para escrita
;
; Retorno em RAX:
;   >=0: descritor de arquivo
;   <0: erro de abertura
; ----------------------------------------

abre_arquivo:

;rsp guarda o endereco do topo da pilha, rbp guarda o ponto de referencia fixo p encontrar infos na pilha
    push rbp 
    mov rbp, rsp

;guarda o que tinha nos registradores antes de chamar a funcao
    push rdx
    push rsi
    push rdi
    push rcx
    push r11

; Prepara os argumentos da syscall open
    mov rax, 2 ; syscall abrir arquivo
    mov rdi, [rbp + 16] ;1 argumento nome
    mov rsi, [rbp + 24] ;2 argumento modo 
    mov rdx, 438 ;3 argumento permissoes 0666 em octal
    
    syscall 

;devolve os registradores como estavam antes menos rax que agora devolve ou um codigo de erro ou um descritor de arquivo
    pop r11
    pop rcx
    pop rdi
    pop rsi
    pop rdx

    pop rbp
    ret

; ----------------------------------------
; fecha_arquivo(fd)
; fecha um arquivo utilizando a syscall close
;
; Parametro:
;   fd: descritor do arquivo a ser fechado
;
; Retorno em RAX:
;   0: sucesso
;   <0: erro no fechamento
; ----------------------------------------

fecha_arquivo:

    push rbp
    mov rbp, rsp
    
    push rdi
    push r11
    push rcx

; Prepara a syscall close
    mov rax, 3
    mov rdi, [rbp + 16]

    syscall
    
    pop rcx
    pop r11
    pop rdi
    pop rbp
    ret

; ----------------------------------------
; le_byte_arquivo(fd, ptr)
; Le um byte do arquivo e armazena no endereco de memoria indicado por ptr
;
; Parametros:
;   fd: descritor de arquivo
; ptr: endereco onde o byte sera armazenado
;
; Retorno em RAX:
;   1: um byte foi lido
;   0: fim do arquivo (EOF)
;   <0: erro de leitura
; ----------------------------------------

le_byte_arquivo:

    push rbp
    mov rbp, rsp

    push rdx
    push rsi
    push rdi
    push rcx
    push r11

    mov rax, 0

    mov rdi, [rbp + 16]
    mov rsi, [rbp + 24]
    mov rdx, 1

    syscall

    pop r11
    pop rcx
    pop rdi
    pop rsi
    pop rdx
    pop rbp
    ret 

; ----------------------------------------
; grava_string_arquivo(fd, buf)
; Grava uma string em um arquivo usando a syscall write
; 
; Parametros:
;   fd: descritor de arquivo
;   buf: endereco da string terminada em NUL
;
; Utiliza tamanho_string para calcular a quantidade de bytes que devem ser escritos, sem incluir o terminador NUL
;
; Retorno em RAX:
;   >=0: quantidade de bytes escritos
;   <0: erro na escrita
; ----------------------------------------

grava_string_arquivo:

    push rbp
    mov rbp, rsp

    push rdx
    push rsi
    push rdi
    push rcx
    push r11

    push qword [rbp + 24]
    call tamanho_string
    add rsp, 8

    mov rdx, rax

    mov rdi, [rbp + 16] ;descritor
    mov rsi, [rbp + 24] ;endereco da string
    mov rax, 1  ;codigo de syscall de escrita

    syscall

    pop r11
    pop rcx
    pop rdx
    pop rsi
    pop rdi
    pop rbp
    ret
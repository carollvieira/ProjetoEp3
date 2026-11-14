
;tarefa3_Grupo20.asm
;Integrantes:
;Mariana (preencha depois com o nusp)
;Gui (preencher)
;Eddy Rodrigues de Souza
;Maria Carolina Sobral Vila Nova de Carvalho Vieira, Nusp:17863881
;
;Descrição da tarefa: O programa lê um arquivo de texto codificado em UTF-8 e grava
;isso em outro arquivo, ele grava o UNICODE de cada caractere, em hexadecimal com o prefixo 0x
;
;Montagem e execução do programa (Linux x86-64):
;   nasm -f elf64 tarefa3-Grupo20.asm -o tarefa3.o
;   ld -o tarefa.o tarefa3
;   ./tarefa
;
;Convenção de chamada da pilha de funções
;   -passa-se os parâmetros pela pilha, com 8 bytes 
;   -Empilha do último para o primeiro parâmetro, dentro da função
;   -Deve-se remover os parâmetros da pilha após o call (soma 8 x nºs de parâmetros ao RSP)
;   -Valor de retorno fica em RAX
;   -[rbp+16]=1º parâmetro e [rbp+24]=2º parâmetro
;   -A função vai salvar e restaurar os registradores, menos RAX;
;   -A syscall vai alterar RCX e R11

;   
; Mapa do arquivo:
;1. Dados (.data e .bss) 
;   2. Programa principal (_start) 
;   3. Terminal: tamanho_string, le_string,escreve_string 
;   4. Arquivos: abre_arquivo, fecha_arquivo,le_byte_arquivo, grava_string_arquivo
;   5. UTF-8: decodifica_utf8 
;   6. Hexadecimal: gera_string_hexadecimal
;
;Definição de constantes utilizadas!

;Número de syscalls
%define SYS_READ 0
%define SYS_WRITE 1
%define SYS_OPEN 2
%define SYS_CLOSE 3
%define SYS_EXIT 60

;Caracteres e descritores 
%define STDIN 0
%define STDOUT 1
%define LF 10

;Modos de utilização do open 
%define MODO_LEITURA 0
%define MODO_ESCRItA 577
%define PERMISSOES 438

;parâmetros utilizados (por convenção)
%define PARAM1 rbp§+16
%define PARAM2 rbp+24
;Quando for utilizar os parâmetros no código, lembre de utilizar entre colchetes




global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0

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
    ; TODO: abrir arquivos usando abre_arquivo
    ; TODO: loop de leitura byte a byte
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; TODO: fechar os arquivos e encerrar com sys_exit
    jmp fim_programa
fim_programa:
    mov RAX,SYS_EXIT
    mov RDI,0
    syscall



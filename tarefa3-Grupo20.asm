
;tarefa3-Grupo20.asm
;Integrantes:
;Mariana (preencha depois com o nusp)
;Gui (preencher)
;Eddy Rodrigues de Sousa, Nusp:17870076
;Maria Carolina Sobral Vila Nova de Carvalho Vieira, Nusp:17863881
;
;Descrição da tarefa: O programa lê um arquivo de texto codificado em UTF-8 e grava
;isso em outro arquivo, ele grava o UNICODE de cada caractere, em hexadecimal com o prefixo 0x
;
;Montagem e execução do programa (Linux x86-64):
;   nasm -f elf64 tarefa3-Grupo20.asm -o tarefa3.o
;   ld tarefa.o -o tarefa3
;   ./tarefa3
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
%define MODO_ESCRITA 577
%define PERMISSOES 438

;parâmetros utilizados (por convenção)
%define PARAM1 rbp+16
%define PARAM2 rbp+24
;Quando for utilizar os parâmetros no código, lembre de utilizar entre colchetes




global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    tabela db '0123456789ABCDEF'

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1
section .text
%ifndef TESTE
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
%endif 
;Seção 3- Terminal
;Responsável: Maria Carolina 
;Funções: tamanho_string (auxiliar), escreve_string, le_string

;tamanho_string(char* buffer)
;Descrição: conta quantos bytes a string ocupa antes do NUL.
;Parâmetros: [PARAM1]= endereço da string 
;Retorno: RAX=quantidade de bytes (SEM NUL)
;Altera: apenas RAX

tamanho_string:
    ;PARA FAZER: implementar
    ret 

;escreve_string(char* buffer)
;Descrição: Escreve na tela uma string terminada em NUL
;Parâmetros: [PARAM1]= endereço da string 
;Altera: nada

escreve_string:
    ;PARA FAZER: implementar
    ret

;le_string(char* buffer, int tam_max)
;Descrição: lê uma linha do teclado até o Enter ser apertado, ou até o limite
;Parâmetros: [PARAM1]= endereço da string 
;            [PARAM2]=tamanho máximo da string
;Retorna em RAX: número de caracteres lidos
;ALtera: RAX

le_string:
    ;PARA FAZER: implementar
    ret

;Seção 4- Arquivos
;Responsável: (vou colocar depois)
;Funções: abre_arquivo,fecha_arquivo,le_byte_arquivo,grava_string_arquivo

;abre_arquivo(char* nome_arquivo, int modo_abertura)
;Descrição: Abre um arquivo com sys_open e usa PERMISSÕES como permissão
;Parâmetros: [PARAM1] = enedereço do nome do arquivo
;            [PARAM2] = modo de abertura (MODO_LEITURA ou MODO_ESCRITA)
;Altera: RAX
;Retorno: por meio de RAX, retorna o descritor do arquivo

abre_arquivo:
    ;PARA FAZER: implementar
    ret

;fecha_arquivo(int descritor_arquivo)
;Descrição: Fecha um arquivo aberto, com sys_close
;Parâmetros: [PARAM1] = descritor do arquivo
;Altera: RAX
;Retorno: nada

fecha_arquivo:
    ;PARA FAZER: implementar
    ret

;le_byte_arquivo(int descritor_arquivo, char* byte_arg)
;Descrição: lê um byte do arquivo com sys_read e guarda o endereço 
;Parâmetros: [PARAM1]= descritor do arquivo
;            [PARAM2]= endereço de onde o byte será guardado
;Altera: RAX
;Retorno: bytes lidos, por meio de RAX

le_byte_arquivo:
    ;PARA FAZER: implementar
    ret

;grava_string_arquivo(int descritor_arquivo, char* buffer)
;Descrição: grava no arquivo uma string, grava o LF, não grava NUL
;Parâmetros: [PARAM1]= descritor do arquivo
;            [PARAM2]=endereço da string
;Altera:RAX
;Retorno: nada

grava_string_arquivo:
    ;PARA FAZER: implementar
    ret

;Seção 5- UTF-8
;Responsável: (vou colocar depois)
;Funções: decodifica_utf8

;decodifica_utf8(int descritor_arquivo, int primeiro_byte)
;Descrição: descobre se a quantidade de bytes que o caractere vem, lê os bytes de continuação e reconstrói o code point
;Parâmetros: [PARAM1]= descritor do arquivo de entrada
;            [PARAM2]=primeiro byte do caractere
;Altera:RAX
;Retorno: Por meio de RAX:code point

decodifica_utf8:
    ;PARA FAZER: implementar
    ret

;Seção 6- Hexadecimal
;Responsável: (vou colocar depois)
;Funções: gera_string_hexadecimal

;gera_string_hexadecimal(int valor, char* buffer)
;Descrição: converte o valor para hexdecimal maiúsculo, com prefixo 0x, sem 0 a esquerda
; e acrescenta LF, termina com NUL
;Parâmetros: [PARAM1]= valor a converter 
;            [PARAM2]=enedreço do buffer
;Altera: nada 
;Retorno: Nada
gera_string_hexadecimal:

push rbp 
mov rbp, rsp 

;salvando os registradores que serão utilizados: 

push rbx
push rcx
push r8
push r10 
push r12 
push r13 
push r14 
push r15

mov r15, [PARAM2] ;;recebe o enredeço do buffer 

mov byte [r15], '0' ;;prefixo 
inc r15 ;avança o ponteiro

mov byte [r15], 'x' ;;prefixo
inc r15
;;R8 = valor original
mov r8, [PARAM1]
;;R12 = achou_digito
mov r12, 0
;;R13 = nibble extarido
;;R14 = deslocamento 
mov r14, 20
;;R15 = posicao atual no buffer
;;RBX = endereço na tabela 
lea rbx, [rel tabela]
;;R10B = caractere hexadecimal extraído da tabela

.prox_nibble:

mov r13, r8         ;;copiamos o numero original
mov rcx, R14        ;;copiamos o deslocamentm em RCX
shr r13, cl         ;;shr desloca o valor para a direita
and r13, 0xF        ;;mantem somente os quatro bits menos significativos


cmp r13, 0 ;; d!= 0
jne .escreve_digito 

cmp r12, 0 ;; achou_digito == true
jne .escreve_digito 

cmp r14, 0            ;;último nibble
je .escreve_digito

jmp .atualiza_nibble 

.escreve_digito:
mov r12, 1            ;; achou digito := true
mov r10b, [rbx + r13] ;;ler um byte da memoria na posicao indicada pelo endereço da tabela + índice R13 
mov [r15], r10b
inc r15               ;;armazena o caracter no buffer

.atualiza_nibble:

cmp r14, 0            ;;se o deslocamento chegou em 0 
je .sai                

sub r14, 4            ;;desloca 
jmp .prox_nibble

.sai:

mov byte [r15], 0x0A  ;; adiciona a quebra de linha e o terminador no buffer
inc r15 

mov byte [r15], 0 

pop r15 
pop r14
pop r13
pop r12
pop r10
pop r8
pop rcx 
pop rbx 

pop rbp 
ret

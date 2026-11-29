;tarefa3-Grupo20.asm
;Integrantes:
;Mariana Keiko Ishiy Correa, Nusp: 17913330
;Luíz Guilherme de Oliveira Pelucio, Nusp:16015736
;Eddy Rodrigues de Sousa, Nusp:17870076
;Maria Carolina Sobral Vila Nova de Carvalho Vieira, Nusp:17863881
;
;Descrição da tarefa: O programa lê um arquivo de texto codificado em UTF-8 e grava
;isso em outro arquivo, ele grava o UNICODE de cada caractere, em hexadecimal com o prefixo 0x
;
;Montagem e execução do programa (Linux x86-64):
;   make (monta e liga)
;   ./tarefa3(executa)
;   make clean (apaga os arquivos gerados)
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

;Tamanho dos buffers
%define TAM_NOME 256

;parâmetros utilizados (por convenção)
%define PARAM1 rbp+16
%define PARAM2 rbp+24
;Quando for utilizar os parâmetros no código, lembre de utilizar entre colchetes




global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    tabela      db '0123456789ABCDEF'

    msg_erro_abertura db "Erro ao abrir o arquivo", LF, 0
section .bss
    nome_entrada resb TAM_NOME
    nome_saida   resb TAM_NOME
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

;Os testes isolados (pasta testes/) definem TESTE e têm o próprio _start
%ifndef TESTE

_start:
    ; solicita e le o nome do arquivo de entrada
    mov rax, msg_entrada
    push rax
    call escreve_string
    add rsp, 8

    push TAM_NOME
    mov rax, nome_entrada
    push rax
    call le_string
    add rsp, 16

    ; solicita e le o nome do arquivo de saida
    mov rax, msg_saida
    push rax
    call escreve_string
    add rsp, 8

    push TAM_NOME
    mov rax, nome_saida
    push rax
    call le_string
    add rsp, 16

    ; abre o arquivo de entrada
    push qword MODO_LEITURA
    push nome_entrada
    call abre_arquivo
    add rsp, 16

    cmp rax, 0
    jl erro_abertura
    mov [descr_entrada], rax

    ; abre o arquivo de saida
    push qword MODO_ESCRITA
    push nome_saida
    call abre_arquivo
    add rsp, 16

    cmp rax, 0
    jl erro_abertura_saida
    mov [descr_saida], rax

    ; le os bytes do arquivo de entrada
.proximo_byte:
    lea rax, [rel byte_arq]
    push rax
    push qword [rel descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    ; verifica se chegou ao fim do arquivo
     cmp rax, 0
    je .fim_leitura
    jl .erro_utf8

    ; pega o primeiro byte que foi lido
    movzx eax, byte [rel byte_arq]

    ; chama a funcao de decodificacao
    push rax
    push qword [rel descr_entrada]
    call decodifica_utf8
    add rsp, 16
    ; verifica se houve erro na decodificacao
    cmp rax, 0
    jl .erro_utf8

    ; transforma o codigo Unicode em hexadecimal
    lea rdx, [rel buffer_hex]
    push rdx
    push rax
    call gera_string_hexadecimal
    add rsp, 16

    ; grava o resultado no arquivo de saida
    lea rax, [rel buffer_hex]
    push rax
    push qword [rel descr_saida]
    call grava_string_arquivo
    add rsp, 16


    ; verifica se aconteceu um erro na escrita
    cmp rax, 0
    jl .erro_utf8

    ; guarda a quantidade de bytes escritos
    push rax

    ; calcula o tamanho da string que queriamos gravar
    lea rax, [rel buffer_hex]
    push rax
    call tamanho_string
    add rsp, 8

    ; recupera a quantidade escrita
    pop rdx

    ; compara os dois tamanhos
    cmp rax, rdx
    jne .erro_utf8

    ; volta para ler o proximo caractere
    jmp .proximo_byte

.fim_leitura:


    ; Fecha os arquivos no caminho de sucesso
    push qword [descr_saida]
    call fecha_arquivo
    add rsp, 8

    push qword [descr_entrada]
    call fecha_arquivo
    add rsp, 8
 
    jmp fim_programa

.erro_utf8:
    ;fecha os arquivos antes de sair
    push qword [rel descr_saida]
    call fecha_arquivo
    add rsp, 8

    push qword [rel descr_entrada]
    call fecha_arquivo
    add rsp, 8

    ; encerra indicando erro
    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

erro_abertura_saida:
    ; Fecha a entrada antes de tratar o erro da saida
    push qword [descr_entrada]
    call fecha_arquivo
    add rsp, 8

erro_abertura:
    ; Exibe mensagem e encerra com codigo de erro
    push msg_erro_abertura
    call escreve_string
    add rsp, 8

    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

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
        push rbp
        mov rbp, rsp
        push rsi 

        mov rsi,[PARAM1]
        mov rax,0
    .laco:
        cmp byte [rsi+rax],0
        je .fim
        add rax, 1
        jmp .laco
    
    .fim:
        pop rsi
        pop rbp
        ret 

;escreve_string(char* buffer)
;Descrição: Escreve na tela uma string terminada em NUL
;Parâmetros: [PARAM1]= endereço da string
;Altera: apenas RAX

escreve_string:
    push rbp
    mov rbp,rsp
    push RDI
    push rsi
    push rdx
    push RCX
    push r11

    push qword [PARAM1]
    call tamanho_string
    add rsp,8

    mov rdx,rax
    mov rax,SYS_WRITE
    mov rdi,STDOUT
    mov rsi,[PARAM1]
    syscall

    pop r11
    pop RCX
    pop rdx
    pop rsi
    pop rdi
    pop rbp
    ret

;le_string(char* buffer, int tam_max)
;Descrição: lê uma linha do teclado até o Enter ser apertado, ou até o limite
;Parâmetros: [PARAM1]= endereço da string
;            [PARAM2]=tamanho máximo da string
;Retorna em RAX: número de caracteres lidos
;Altera: RAX

le_string: 
le_string:
    push rbp
    mov rbp, rsp
    push rdi
    push rsi
    push rdx
    push rcx 
    push rcx
    push r11
    push rbx
    push r12

    mov rbx,[PARAM1]
    mov r12,0

    .laco:
        mov rax,[PARAM2]
        dec rax
        cmp r12, rax 
        cmp r12, rax
        jge .fim

        mov rax,SYS_READ
        mov rdi, STDIN
        lea rsi, [rbx+r12]
        mov rdx,1
        syscall

        cmp rax,0
        jle .fim

        cmp byte [rbx+r12],LF
        je .fim

        inc r12
        jmp .laco
    .fim:
        mov byte [rbx+r12],0
        mov rax,r12
    
    pop r12 

    pop r12
    pop rbx
    pop r11
    pop rcx
    pop rdx
    pop rsi
    pop rdi
    pop rbp
    ret

;Seção 4- Arquivos
;Responsável: (Mariana Keiko Ishiy Correa)
;Funções: abre_arquivo,fecha_arquivo,le_byte_arquivo,grava_string_arquivo

;abre_arquivo(char* nome_arquivo, int modo_abertura)
;Descrição: Abre um arquivo com sys_open e usa PERMISSOES como permissão
;Parâmetros: [PARAM1] = endereço do nome do arquivo
;            [PARAM2] = modo de abertura (MODO_LEITURA ou MODO_ESCRITA)
;Descrição: Abre um arquivo com sys_open e usa PERMISSÕES como permissão
;Parâmetros: nome = enedereço do nome do arquivo
;            modo = modo de abertura (MODO_LEITURA ou MODO_ESCRITA)
;Altera: RAX
;Retorno: por meio de RAX, retorna o descritor do arquivo (>=0) ou erro de abertura (<0)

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


;fecha_arquivo(int descritor_arquivo)
;Descrição: Fecha um arquivo aberto, com sys_close
;Parâmetros: fd = descritor do arquivo
;Altera: RAX
;Retorno: 0 (sucesso) ou <0 (erro de fechamento)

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

;le_byte_arquivo(int descritor_arquivo, char* byte_arq)
;Descrição: lê um byte do arquivo com sys_read e guarda o endereço 
;Parâmetros: [PARAM1]= descritor do arquivo
;            [PARAM2]= endereço onde o byte lido será guardado

;le_byte_arquivo(int descritor_arquivo, char* byte_arg)
;Descrição: lê um byte do arquivo com sys_read e guarda o byte lido
;Parâmetros: fd= descritor do arquivo
;            ptr= endereço de onde o byte será guardado
;Altera: RAX
;Retorno: bytes lidos, por meio de RAX (>=0) ou erro de leitura (<0)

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


;grava_string_arquivo(int descritor_arquivo, char* buffer)
;Descrição: grava no arquivo uma string, grava o LF, não grava NUL
;Parâmetros: fd= descritor do arquivo
;            buf=endereço da string terminado em NUL
;Altera:RAX
;Retorno: quantidade de byter escritos (>=0) ou erro (<0)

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

;Seção 5- UTF-8
;Responsável: (vou colocar depois)
;Funções: decodifica_utf8

;decodifica_utf8(int descritor_arquivo, int primeiro_byte)
;Descrição: descobre se a quantidade de bytes que o caractere ocupa, lê os bytes de continuação e reconstrói o code point
;Parâmetros: [PARAM1]= descritor do arquivo de entrada
;            [PARAM2]=primeiro byte do caractere
;Altera:RAX
;Retorno: Por meio de RAX:code point


decodifica_utf8:
    push rbp
    mov rbp, rsp
    push rbx
    sub rsp, 8

    ;primeiro byte
    movzx eax, byte [PARAM2]

    ;se for ASCII, ja temos o resultado
    test al, 0x80
    jz .fim

    ; verifica se o caractere tem 2 bytes
    mov ebx, eax
    and ebx, 0xE0
    cmp ebx, 0xC0
    je .dois_bytes

    ; verifica se o caractere tem 3 bytes
    mov ebx, eax
    and ebx, 0xF0
    cmp ebx, 0xE0
    je .tres_bytes

    ; verifica se o caractere tem 4 bytes
    mov ebx, eax
    and ebx, 0xF8
    cmp ebx, 0xF0
    je .quatro_bytes

    jmp .erro

.dois_bytes:

    ;guarda os bits do primeiro byte
    movzx ebx, byte [PARAM2]
    and ebx, 0x1F
    cmp ebx, 2
    jb .erro

    ;o segundo byte do arquivo
    lea rax, [rbp-16]
    push rax
    push qword [PARAM1]
    call le_byte_arquivo
    add rsp, 16

    cmp rax, 1
    jne .erro

    ;verifica se o segundo byte comeca com 10
    movzx eax, byte [rbp-16]
    and eax, 0xC0
    cmp eax, 0x80
    jne .erro

    ;junta os bits dos dois bytes
    shl ebx, 6
    movzx eax, byte [rbp-16]
    and eax, 0x3F
    or eax, ebx
    jmp .fim


.tres_bytes:
    ; guarda os bits do primeiro byte
    movzx ebx, byte [PARAM2]
    and ebx, 0x0F

    ; le o segundo byte
    lea rax, [rbp-16]
    push rax
    push qword [PARAM1]
    call le_byte_arquivo
    add rsp, 16

    ;confere se conseguiu ler
    cmp rax, 1
    jne .erro

    ;verifica se comeca com 10
    movzx eax, byte [rbp-16]
    and eax, 0xC0
    cmp eax, 0x80
    jne .erro

    ; evita sequencias de 3 bytes maiores que o necessario
    cmp byte [PARAM2], 0xE0
    jne .segundo_byte_ok

    cmp byte [rbp-16], 0xA0
    jb .erro

.segundo_byte_ok:
    cmp byte [PARAM2], 0xED
    jne .continua_3

    cmp byte [rbp-16], 0x9F
    ja .erro

.continua_3:

    ;junta os bits do segundo byte
    shl ebx, 6
    movzx eax, byte [rbp-16]
    and eax, 0x3F
    or ebx, eax

    ;le o terceiro byte
    lea rax, [rbp-16]
    push rax
    push qword [PARAM1]
    call le_byte_arquivo
    add rsp, 16

    cmp rax, 1
    jne .erro

    ;verifica o terceiro byte
    movzx eax, byte [rbp-16]
    and eax, 0xC0
    cmp eax, 0x80
    jne .erro

    ;junta os ultimos bits
    shl ebx, 6
    movzx eax, byte [rbp-16]
    and eax, 0x3F
    or ebx, eax

    mov eax, ebx
    jmp .fim

.quatro_bytes:
    ; o primeiro byte deve estar entre F0 e F4
    cmp byte [PARAM2], 0xF4
    ja .erro

    ; guarda os bits do primeiro byte
    movzx ebx, byte [PARAM2]
    and ebx, 0x07

    ; faltam ler tres bytes
    mov byte [rbp-15], 3

.proximo_byte_4:
    lea rax, [rbp-16]
    push rax
    push qword [PARAM1]
    call le_byte_arquivo
    add rsp, 16

    cmp rax, 1
    jne .erro

    ; verifica se o byte comeca com 10
    movzx eax, byte [rbp-16]
    and eax, 0xC0
    cmp eax, 0x80
    jne .erro

    ; verifica o limite do primeiro byte de continuacao

    ; verifica o primeiro byte de continuacao
    cmp byte [rbp-15], 3
    jne .continua_4

    ; se comeca com F0, precisa ser pelo menos 90
    cmp byte [PARAM2], 0xF0
    jne .verifica_f4

    cmp byte [rbp-16], 0x90
    jb .erro
    jmp .continua_4

.verifica_f4:
    ; se comeca com F4, nao pode passar de 8F
    cmp byte [PARAM2], 0xF4
    jne .continua_4

    cmp byte [rbp-16], 0x8F
    ja .erro

.continua_4:

    ; junta os seis bits ao resultado
    shl ebx, 6
    movzx eax, byte [rbp-16]
    and eax, 0x3F
    or ebx, eax

    ; repete ate ler os tres bytes
    dec byte [rbp-15]
    jnz .proximo_byte_4

    mov eax, ebx
    jmp .fim

.erro:
    mov rax, -1

.fim:
    add rsp, 8
    pop rbx
    pop rbp
    ret

;Seção 6- Hexadecimal
;Responsável: Eddy
;Funções: gera_string_hexadecimal

;gera_string_hexadecimal(int valor, char* buffer)
;Descrição: converte o valor para hexadecimal maiúsculo, com prefixo 0x, sem 0 à esquerda
; e acrescenta LF, termina com NUL
;Parâmetros: [PARAM1]= valor a converter 
;            [PARAM2]=endereço do buffer
;Altera: nada
;Parâmetros: [PARAM1]= valor a converter
;            [PARAM2]=endereço do buffer
;Altera:RAX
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

    mov r15, [PARAM2]   ;;recebe o endereço do buffer 

    mov byte [r15], '0' ;;prefixo 
    inc r15             ;;avança o ponteiro

    mov byte [r15], 'x' ;;prefixo
    inc r15

    ;;R8 = valor original
    mov r8, [PARAM1]
    ;;R12 = achou_digito
    mov r12, 0
    ;;R13 = nibble extraído
    ;;R14 = deslocamento (20 = nibble mais significativo de 0x10FFFF)
    mov r14, 20
    ;;R15 = posição atual no buffer
    ;;RBX = endereço da tabela
    lea rbx, [rel tabela]
    ;;R10B = caractere hexadecimal extraído da tabela

.prox_nibble:
    mov r13, r8         ;;copiamos o número original
    mov rcx, r14        ;;copiamos o deslocamento em RCX
    shr r13, cl         ;;shr desloca o valor para a direita
    and r13, 0xF        ;;mantém somente os quatro bits menos significativos

    cmp r13, 0          ;;d != 0
    jne .escreve_digito 

    cmp r12, 0          ;;achou_digito == true
    jne .escreve_digito 

    cmp r14, 0          ;;último nibble
    je .escreve_digito

    jmp .atualiza_nibble 

.escreve_digito:
    mov r12, 1            ;;achou_digito := true
    mov r10b, [rbx + r13] ;;lê o caractere da tabela na posição R13
    mov [r15], r10b       ;;armazena o caractere no buffer
    inc r15

.atualiza_nibble:
    cmp r14, 0            ;;se o deslocamento chegou em 0 
    je .sai                

    sub r14, 4            ;;próximo nibble
    jmp .prox_nibble

.sai:
    mov byte [r15], 0x0A  ;;adiciona a quebra de linha e o terminador no buffer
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

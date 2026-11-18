global _start 

%define TESTE 
%include "../tarefa3-Grupo20.asm"

section .text 

_start: 

;teste 1: 0x7F 

mov rax, 0x7F 
lea rdi, [rel buffer_hex]

push rdi 
push rax
call gera_string_hexadecimal 
add rsp, 16 

;write 
mov rax, SYS_WRITE 
mov rdi, STDOUT 
lea rsi, [rel buffer_hex] 
mov rdx, 5 
syscall 

;teste 2: 0x800 

mov rax, 0x800 
lea rdi, [rel buffer_hex]

push rdi 
push rax 
 
call gera_string_hexadecimal
add rsp, 16 

mov rax, SYS_WRITE 
mov rdi, STDOUT 
lea rsi, [rel buffer_hex]
mov rdx, 6
syscall 

;teste 3: 0x80 

mov rax, 0x80 
lea rdi, [rel buffer_hex]

push rdi 
push rax 
 
call gera_string_hexadecimal
add rsp, 16 

mov rax, SYS_WRITE 
mov rdi, STDOUT 
lea rsi, [rel buffer_hex]
mov rdx, 5
syscall 

;teste 4: 7FF 

mov rax, 0x7FF  
lea rdi, [rel buffer_hex]

push rdi 
push rax 
 
call gera_string_hexadecimal
add rsp, 16 

mov rax, SYS_WRITE 
mov rdi, STDOUT 
lea rsi, [rel buffer_hex]
mov rdx, 6
syscall 

;teste 5: 0xFFFF 

mov rax, 0xFFFF  
lea rdi, [rel buffer_hex]

push rdi 
push rax 
 
call gera_string_hexadecimal
add rsp, 16 

mov rax, SYS_WRITE 
mov rdi, STDOUT 
lea rsi, [rel buffer_hex]
mov rdx, 7
syscall 

;teste 6: 0x10000 
mov rax, 0x10000 
lea rdi, [rel buffer_hex]

push rdi 
push rax 
 
call gera_string_hexadecimal
add rsp, 16 

mov rax, SYS_WRITE 
mov rdi, STDOUT 
lea rsi, [rel buffer_hex]
mov rdx, 8
syscall 

;teste 7: 0x10FFFF
mov rax, 0x10FFFF  
lea rdi, [rel buffer_hex]

push rdi 
push rax 
 
call gera_string_hexadecimal
add rsp, 16 

mov rax, SYS_WRITE 
mov rdi, STDOUT 
lea rsi, [rel buffer_hex]
mov rdx, 9
syscall 

;teste 8: 0x0

mov rax, 0
lea rdi, [rel buffer_hex]

push rdi
push rax

call gera_string_hexadecimal
add rsp, 16

mov rax, SYS_WRITE
mov rdi, STDOUT
lea rsi, [rel buffer_hex]
mov rdx, 4
syscall

;teste 9: 0xE7

mov rax, 0xE7
lea rdi, [rel buffer_hex]

push rdi
push rax

call gera_string_hexadecimal
add rsp, 16

mov rax, SYS_WRITE
mov rdi, STDOUT
lea rsi, [rel buffer_hex]
mov rdx, 5
syscall

;fim 
mov rax, SYS_EXIT 
mov rdi, 0
syscall 

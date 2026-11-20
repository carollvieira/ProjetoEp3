#Makefile, utilize make para montar e make clean para limpar
tarefa3: tarefa3.o
	ld tarefa3.o -o tarefa3
tarefa3.o: tarefa3-Grupo20.asm
	nasm -f elf64 tarefa3-Grupo20.asm -o tarefa3.o
clean: 
	rm -f tarefa3.o tarefa3
.PHONY:clean


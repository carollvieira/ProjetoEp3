
ASM = tarefa3_Grupo20.asm
OBJ = tarefa3.o
EXEC = tarefa3

all: $(EXEC)

$(OBJ): $(ASM)
	nasm -f elf64 $(ASM) -o $(OBJ)

$(EXEC): $(OBJ)
	ld $(OBJ) -o $(EXEC)

clean:
	rm -f $(OBJ) $(EXEC)

test: $(EXEC)
	mkdir -p testes
	printf 'ABC' > testes/entrada.txt
	printf '0x41\n0x42\n0x43\n' > testes/esperada.txt
	printf 'testes/entrada.txt\ntestes/saida.txt\n' | ./$(EXEC)
	diff -u testes/esperada.txt testes/saida.txt
	@echo "Teste passou!"

.PHONY: all clean test

# ProjetoEp3# Tarefa 3 – Decodificador UTF-8 em NASM x86-64

MAC0216 – Técnicas de Programação I · Grupo 20 · Prof. Dr. Helder Oliveira

O programa lê um arquivo de texto em UTF-8 e grava em outro arquivo o code point
Unicode de cada caractere, em hexadecimal maiúsculo com prefixo `0x`, um por linha.

## Integrantes
- Maria Carolina Sobral Vila Nova de Carvalho Vieira – 17863881
- Mariana Keiko Ishiy Correa – 17913330
- Luís Guilherme de Oliveira Pelucio – 16015736
- Eddy Rodrigues de Sousa – 17870076

## Como montar e executar (Linux x86-64)
    make            # monta e liga
    ./tarefa3       # pede o arquivo de entrada e o de saída
    make clean      # apaga os arquivos gerados

## Como testar
    diff saidas_esperadas/teste1_ascii_saida.txt minha_saida.txt
    bash testes/teste_limites.sh

## Estrutura
- `tarefa3-Grupo20.asm` – código-fonte
- `Makefile` – montagem e ligação
- `entradas/`, `saidas_esperadas/` – arquivos de teste fornecidos
- `testes/` – testes isolados das funções e de casos-limite
- `relatorio/relatorio.pdf` – relatório
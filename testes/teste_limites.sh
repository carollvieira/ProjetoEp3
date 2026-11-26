
#!/bin/bash
set -e

cd "$(dirname "$0")/.."

# testa os limites de 1 e 2 bytes
printf '\x7F\xC2\x80' > /tmp/ep3_entrada.txt
printf '0x7F\n0x80\n' > /tmp/ep3_esperada.txt

printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null

diff -u /tmp/ep3_esperada.txt /tmp/ep3_saida.txt

echo "Teste dos limites de 1 e 2 bytes passou"

# testa os limites de 2 e 3 bytes
printf '\xDF\xBF\xE0\xA0\x80' > /tmp/ep3_entrada.txt
printf '0x7FF\n0x800\n' > /tmp/ep3_esperada.txt

printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null

diff -u /tmp/ep3_esperada.txt /tmp/ep3_saida.txt

echo "Teste dos limites de 2 e 3 bytes passou"

# testa os limites de 3 e 4 bytes
printf '\xEF\xBF\xBF\xF0\x90\x80\x80\xF4\x8F\xBF\xBF' > /tmp/ep3_entrada.txt
printf '0xFFFF\n0x10000\n0x10FFFF\n' > /tmp/ep3_esperada.txt

printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null

diff -u /tmp/ep3_esperada.txt /tmp/ep3_saida.txt

echo "Teste dos limites de 3 e 4 bytes passou"

: > /tmp/ep3_entrada.txt

printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null

if [ -s /tmp/ep3_saida.txt ]; then
    echo "Erro: a saida deveria estar vazia"
    exit 1
fi

echo "Teste de arquivo vazio passou"

# testa arquivo sem quebra de linha no final
printf 'Açあ😎' > /tmp/ep3_entrada.txt
printf '0x41\n0xE7\n0x3042\n0x1F60E\n' > /tmp/ep3_esperada.txt

printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null

diff -u /tmp/ep3_esperada.txt /tmp/ep3_saida.txt

echo "Teste sem quebra de linha final passou"

# testa varias quebras de linha
printf 'A\n\n\nB\n' > /tmp/ep3_entrada.txt
printf '0x41\n0xA\n0xA\n0xA\n0x42\n0xA\n' > /tmp/ep3_esperada.txt

printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null

diff -u /tmp/ep3_esperada.txt /tmp/ep3_saida.txt

echo "Teste de varias quebras de linha passou"

# testa uma sequencia UTF-8 invalida (overlong)
printf '\xC0\x80' > /tmp/ep3_entrada.txt

# o programa deve terminar com erro
if printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null; then
    echo "Erro: o programa aceitou uma sequencia invalida"
    exit 1
fi

# verifica se nada foi gravado
if [ -s /tmp/ep3_saida.txt ]; then
    echo "Erro: o programa gravou uma sequencia invalida"
    exit 1
fi

echo "Teste de UTF-8 invalido passou"

printf '\xE0\x80\x80' > /tmp/ep3_entrada.txt

if printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null; then
    echo "Erro: aceitou UTF-8 invalido de 3 bytes"
    exit 1
fi

if [ -s /tmp/ep3_saida.txt ]; then
    echo "Erro: gravou uma sequencia invalida"
    exit 1
fi

echo "Teste de UTF-8 invalido de 3 bytes passou"
# testa uma sequencia invalida de 4 bytes
printf '\xF0\x80\x80\x80' > /tmp/ep3_entrada.txt

if printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null; then
    echo "Erro: aceitou UTF-8 invalido de 4 bytes"
    exit 1
fi

if [ -s /tmp/ep3_saida.txt ]; then
    echo "Erro: gravou uma sequencia invalida"
    exit 1
fi

echo "Teste de UTF-8 invalido de 4 bytes passou"
# testa um valor acima do limite do Unicode
printf '\xF4\x90\x80\x80' > /tmp/ep3_entrada.txt

if printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null; then
    echo "Erro: aceitou um valor acima do limite Unicode"
    exit 1
fi

if [ -s /tmp/ep3_saida.txt ]; then
    echo "Erro: gravou um valor Unicode invalido"
    exit 1
fi

echo "Teste do limite maximo Unicode passou"
# testa um codigo reservado do UTF-16
printf '\xED\xA0\x80' > /tmp/ep3_entrada.txt

if printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null; then
    echo "Erro: aceitou um surrogate UTF-16"
    exit 1
fi

if [ -s /tmp/ep3_saida.txt ]; then
    echo "Erro: gravou um surrogate invalido"
    exit 1
fi

echo "Teste de surrogate UTF-16 passou"
# testa os primeiros bytes invalidos F5, F6 e F7
for byte in F5 F6 F7; do
    printf '%b' "\\x${byte}\\x80\\x80\\x80" > /tmp/ep3_entrada.txt

    if printf '/tmp/ep3_entrada.txt\n/tmp/ep3_saida.txt\n' | ./tarefa3 > /dev/null; then
        echo "Erro: aceitou o byte $byte"
        exit 1
    fi

    if [ -s /tmp/ep3_saida.txt ]; then
        echo "Erro: gravou o byte invalido $byte"
        exit 1
    fi

    echo "Teste do byte $byte passou"
done
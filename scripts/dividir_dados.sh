#!/usr/bin/env bash
# Divide as 10 000 linhas físicas do corpus em 80% treino e 20% teste.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CORPUS="${1:-$ROOT/corpus/frasesPublico10000.txt}"
SEED="${SEED:-42}"
[[ -f "$CORPUS" ]] || { echo "Erro: corpus não encontrado: $CORPUS" >&2; exit 1; }
mkdir -p "$ROOT/corpus"
TOTAL=$(wc -l < "$CORPUS")
if (( TOTAL == 0 )); then echo "Erro: corpus vazio." >&2; exit 1; fi
TREINO=$(( TOTAL * 80 / 100 ))
# A fonte pseudoaleatória determinística torna a mesma seed reprodutível.
shuf --random-source=<(awk -v s="$SEED" 'BEGIN { x=s+0; for(i=0;i<2000000;i++){ x=(1103515245*x+12345)%2147483648; printf "%c", int(x%256) } }') "$CORPUS" |
awk -v n="$TREINO" -v d="$ROOT/corpus" 'NR<=n {print > (d "/treino.txt"); next} {print > (d "/teste.txt")} END {close(d "/treino.txt"); close(d "/teste.txt")}'
printf 'Divisão concluída (seed=%s): %s linhas de treino e %s de teste.\n' "$SEED" "$TREINO" "$((TOTAL-TREINO))"

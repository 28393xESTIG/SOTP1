#!/usr/bin/env bash
# Abreviação por prefixo mínimo que distingue cada palavra do vocabulário.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TREINO="${1:-$ROOT/corpus/treino.txt}"
SAIDA="${2:-$ROOT/resultados/abreviaturas_truncagem.txt}"
[[ -f "$TREINO" ]] || { echo "Execute primeiro dividir_dados.sh." >&2; exit 1; }
mkdir -p "$(dirname "$SAIDA")"
LC_ALL=C.UTF-8 awk '
{ linha=tolower($0); gsub(/[^[:alpha:]]+/," ",linha); n=split(linha,a,/ +/); for(i=1;i<=n;i++) if(a[i]~/[[:alpha:]]/) seen[a[i]]=1 }
END {
 for(w in seen) words[++N]=w
 # Conta todos os prefixos uma única vez: O(total de caracteres), não O(N²).
 for(i=1;i<=N;i++) { w=words[i]; for(k=1;k<=length(w);k++) freq[k SUBSEP substr(w,1,k)]++ }
 for(i=1;i<=N;i++) {
   w=words[i]; L=length(w); k=1
   while(k<L && freq[k SUBSEP substr(w,1,k)]>1) k++
   print substr(w,1,k) "\t" w
 }
}' "$TREINO" | sort -k2,2 > "$SAIDA"
echo "Dicionário de truncagem criado: $SAIDA"

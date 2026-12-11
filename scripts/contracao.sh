#!/usr/bin/env bash
# Abreviação por contração: remove vogais internas, mantendo a primeira letra.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TREINO="${1:-$ROOT/corpus/treino.txt}"
SAIDA="${2:-$ROOT/resultados/abreviaturas_contracao.txt}"
[[ -f "$TREINO" ]] || { echo "Execute primeiro dividir_dados.sh." >&2; exit 1; }
mkdir -p "$(dirname "$SAIDA")"
LC_ALL=C.UTF-8 awk '
function eh_vogal(c) { return tolower(c) ~ /^[aeiouáéíóúâêôãõàü]$/ }
{ linha=tolower($0); gsub(/[^[:alpha:]]+/, " ", linha); n=split(linha,a,/ +/); for(i=1;i<=n;i++) if(a[i]~/[[:alpha:]]/) freq[a[i]]++ }
END {
  for(w in freq) {
    ab=""; L=length(w)
    for(i=1;i<=L;i++) { c=substr(w,i,1); if(i==1 || !eh_vogal(c)) ab=ab c }
    if(ab=="") ab=w
    print ab "\t" w
  }
}' "$TREINO" | sort -k2,2 > "$SAIDA"
echo "Dicionário de contração criado: $SAIDA"

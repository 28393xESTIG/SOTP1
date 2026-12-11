#!/usr/bin/env bash
# Contração adaptativa: reinsere vogais até resolver as colisões.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TREINO="${1:-$ROOT/corpus/treino.txt}"
SAIDA="${2:-$ROOT/resultados/abreviaturas_contracao.txt}"
[[ -f "$TREINO" ]] || { echo "Execute primeiro dividir_dados.sh." >&2; exit 1; }
mkdir -p "$(dirname "$SAIDA")"
LC_ALL=C.UTF-8 awk '
function eh_vogal(c) { return tolower(c) ~ /^[aeiouáéíóúâêôãõàü]$/ }
{ linha=tolower($0); gsub(/[^[:alpha:]]+/, " ", linha); n=split(linha,a,/ +/); for(i=1;i<=n;i++) if(a[i]~/[[:alpha:]]/) freq[a[i]]++ }
function abreviar(w, manter,   ab,i,c,v) {
  ab=""; v=0
  for(i=1;i<=length(w);i++) {
    c=substr(w,i,1)
    if(i==1 || !eh_vogal(c)) ab=ab c
    else if(++v<=manter) ab=ab c
  }
  return ab
}
END {
  for(w in freq) abrev[w]=abreviar(w,0)
  do {
    for(k in contagem) delete contagem[k]
    for(w in freq) contagem[abrev[w]]++
    mudou=0
    for(w in freq) {
      if(contagem[abrev[w]]>1 && abrev[w]!=w) {
        abrev[w]=abreviar(w,++vogais[w])
        mudou=1
      }
    }
  } while(mudou)
  for(w in freq) print abrev[w] "\t" w
}' "$TREINO" | sort -k2,2 > "$SAIDA"
echo "Dicionário de contração criado: $SAIDA"

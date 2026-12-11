#!/usr/bin/env bash
# Método 3: prefixo + última letra; aumenta o prefixo apenas onde há colisões.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TREINO="${1:-$ROOT/corpus/treino.txt}"
SAIDA="${2:-$ROOT/resultados/abreviaturas_metodo3.txt}"
[[ -f "$TREINO" ]] || { echo "Execute primeiro dividir_dados.sh." >&2; exit 1; }
mkdir -p "$(dirname "$SAIDA")"
LC_ALL=C.UTF-8 awk '
{ linha=tolower($0); gsub(/[^[:alpha:]]+/," ",linha); n=split(linha,a,/ +/); for(i=1;i<=n;i++) if(a[i]~/[[:alpha:]]/) seen[a[i]]=1 }
END {
 for(w in seen) { words[++N]=w; k[w]=(length(w)>2?2:length(w)) }
 # Em cada iteração, só os candidatos repetidos ganham mais uma letra.
 for(iter=1;iter<=100;iter++) {
   delete count; delete cand
   for(i=1;i<=N;i++) { w=words[i]; L=length(w); if(k[w]>=L) c=w; else c=substr(w,1,k[w]) substr(w,L,1); cand[w]=c; count[c]++ }
   changed=0
   for(i=1;i<=N;i++) { w=words[i]; if(count[cand[w]]>1 && k[w]<length(w)) { k[w]++; changed++ } }
   if(changed==0) break
 }
 for(i=1;i<=N;i++) { w=words[i]; print cand[w] "\t" w }
}' "$TREINO" | sort -k2,2 > "$SAIDA"
echo "Dicionário do método 3 criado: $SAIDA"

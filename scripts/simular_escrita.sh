#!/usr/bin/env bash
# Aplica cada dicionário ao conjunto de teste e calcula as métricas pedidas.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TESTE="${1:-$ROOT/corpus/teste.txt}"
[[ -f "$TESTE" ]] || { echo "Execute primeiro dividir_dados.sh." >&2; exit 1; }
mkdir -p "$ROOT/resultados"
for metodo in contracao truncagem metodo3; do
  DIC="$ROOT/resultados/abreviaturas_${metodo}.txt"
  [[ -f "$DIC" ]] || { echo "Falta $DIC; gere primeiro os dicionários." >&2; exit 1; }
  OUT="$ROOT/resultados/texto_${metodo}.txt"
  MET="$ROOT/resultados/metricas_${metodo}.txt"
  LC_ALL=C.UTF-8 awk -F '\t' -v out="$OUT" -v met="$MET" '
  FNR==NR { mapa[$2]=$1; next }
  {
    original=$0; convertido=""; resto=$0
    while (match(resto,/[[:alpha:]]+/)) {
      antes=substr(resto,1,RSTART-1); palavra=substr(resto,RSTART,RLENGTH)
      convertido=convertido antes
      chave=tolower(palavra)
      if (chave in mapa && mapa[chave]!=chave) {
        ab=mapa[chave]
        if (palavra==toupper(palavra)) ab=toupper(ab)
        else if (substr(palavra,1,1)==toupper(substr(palavra,1,1))) ab=toupper(substr(ab,1,1)) substr(ab,2)
        convertido=convertido ab; substituidas++
      } else convertido=convertido palavra
      resto=substr(resto,RSTART+RLENGTH)
    }
    convertido=convertido resto
    print convertido > out
    chars_orig+=length(original); chars_abrev+=length(convertido)
  }
  END {
    if(chars_orig>0) poupanca=(chars_orig-chars_abrev)*100/chars_orig; else poupanca=0
    printf "Palavras substituídas: %d\nCaracteres originais: %d\nCaracteres após substituição: %d\nPoupança: %.2f%%\n", substituidas,chars_orig,chars_abrev,poupanca > met
  }' "$DIC" "$TESTE"
  printf '%-12s ' "$metodo"; cat "$MET"
done

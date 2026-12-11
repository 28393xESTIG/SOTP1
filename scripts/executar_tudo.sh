#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
"$ROOT/scripts/dividir_dados.sh"
"$ROOT/scripts/contracao.sh"
"$ROOT/scripts/truncagem.sh"
"$ROOT/scripts/metodo3.sh"
"$ROOT/scripts/simular_escrita.sh"
echo "Projeto executado. Consulte a pasta resultados/."

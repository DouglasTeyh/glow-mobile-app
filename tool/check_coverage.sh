#!/usr/bin/env bash
set -euo pipefail

threshold="${1:-60}"
file="coverage/lcov.info"

if [[ ! -f "$file" ]]; then
  echo "Arquivo $file não encontrado. Rode flutter test --coverage primeiro."
  exit 1
fi

percent="$(awk -F: '/^LH:/{hit+=$2} /^LF:/{total+=$2} END {if (total == 0) print 0; else printf "%.2f", (hit/total)*100}' "$file")"

echo "Cobertura de linhas: ${percent}% (mínimo: ${threshold}%)"

if awk -v p="$percent" -v t="$threshold" 'BEGIN { exit !(p >= t) }'; then
  exit 0
fi

echo "Cobertura abaixo do mínimo exigido."
exit 1

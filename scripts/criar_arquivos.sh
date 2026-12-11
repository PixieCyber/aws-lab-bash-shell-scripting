#!/usr/bin/env bash
# ------------------------------------------------------------------
# criar_arquivos.sh
# Cria lotes de 25 arquivos vazios (0 KB) com numeração crescente.
# A cada execução, continua a partir do maior número já existente.
#
# Uso:   ./criar_arquivos.sh [nome] [diretorio]
# Ex.:   ./criar_arquivos.sh gabrielly arquivos
# ------------------------------------------------------------------
set -euo pipefail

NOME="${1:-gabrielly}"      # prefixo dos arquivos (<seuNome>)
DIR="${2:-arquivos}"        # diretório de destino
QTD=25                      # tamanho do lote

# 1) Cria o diretório (não falha se já existir)
mkdir -p "$DIR"

# 2) Descobre o maior número já existente (sem hardcode)
ultimo=0
shopt -s nullglob
for arquivo in "$DIR/$NOME"[0-9]*; do
  numero="${arquivo##*/}"
  numero="${numero#"$NOME"}"
  [[ "$numero" =~ ^[0-9]+$ ]] || continue      # ignora nomes fora do padrão
  if (( 10#$numero > ultimo )); then
    ultimo=$(( 10#$numero ))
  fi
done

# 3) Cria o próximo lote: ultimo+1 ... ultimo+25
inicio=$(( ultimo + 1 ))
fim=$(( ultimo + QTD ))
for (( i = inicio; i <= fim; i++ )); do
  touch "$DIR/${NOME}${i}"
done

echo "Lote criado: ${NOME}${inicio} até ${NOME}${fim} em ./${DIR}"

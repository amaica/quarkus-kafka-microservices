#!/usr/bin/env bash
# Abre a UI do Kafka no browser (substitui Conduktor Desktop, descontinuado).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if ! docker compose ps --status running 2>/dev/null | rg -q 'cotacao-kafka-ui|kafka-ui'; then
  echo "==> Subindo Kafka UI (+ infra se preciso)..."
  docker compose up -d
fi

URL="http://localhost:8088"
echo "==> Kafka UI: $URL"
echo "    Cluster ja vem configurado: local (kafka:29092)"
if command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$URL" >/dev/null 2>&1 || true
fi

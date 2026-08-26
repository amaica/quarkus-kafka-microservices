#!/usr/bin/env bash
# Para containers da infra do cotacao (e avisa se Quarkus ainda estiver rodando).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

echo "==> Parando Postgres + Kafka..."
docker compose down

# mata quarkus:dev órfão desta pasta, se houver
pkill -f "$ROOT/.*quarkus:dev" 2>/dev/null || true
echo "OK. Infra parada."

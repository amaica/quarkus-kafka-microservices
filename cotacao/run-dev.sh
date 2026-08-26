#!/usr/bin/env bash
# Sobe infra (Postgres+Kafka) e roda cotacao em modo Quarkus Dev.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

# Java 17+ (Quarkus 2.x / release 11). Evita JDK 7/8 do PATH (ex.: SIGAA).
if [[ -z "${JAVA_HOME:-}" || ! -x "${JAVA_HOME}/bin/java" ]]; then
  for cand in \
    /usr/lib/jvm/java-17-openjdk-amd64 \
    /usr/lib/jvm/java-21-openjdk-amd64 \
    /usr/lib/jvm/java-1.17.0-openjdk-amd64 \
    /usr/lib/jvm/java-1.21.0-openjdk-amd64
  do
    if [[ -x "$cand/bin/java" ]]; then
      export JAVA_HOME="$cand"
      break
    fi
  done
fi
export PATH="${JAVA_HOME}/bin:${PATH}"

echo "==> JAVA_HOME=$JAVA_HOME"
java -version

if ! command -v docker >/dev/null 2>&1; then
  echo "ERRO: Docker não encontrado. Instale/inicie o Docker."
  exit 1
fi

echo "==> Subindo Postgres + Kafka (docker compose)..."
docker compose up -d

echo "==> Aguardando Postgres em :5432..."
for i in $(seq 1 40); do
  if docker compose exec -T postgres pg_isready -U postgres -d quotationdb >/dev/null 2>&1; then
    echo "    Postgres OK"
    break
  fi
  sleep 1
  if [[ "$i" -eq 40 ]]; then
    echo "ERRO: Postgres não respondeu a tempo."
    exit 1
  fi
done

echo "==> Aguardando Kafka em :9092..."
for i in $(seq 1 60); do
  if (echo >/dev/tcp/127.0.0.1/9092) >/dev/null 2>&1; then
    echo "    Kafka porta OK"
    break
  fi
  sleep 1
  if [[ "$i" -eq 60 ]]; then
    echo "AVISO: Kafka ainda não abriu :9092 — Quarkus pode falhar no messaging."
  fi
done

echo
echo "==> Quarkus Dev"
echo "    App:    http://localhost:8080/"
echo "    Dev UI: http://localhost:8080/q/dev/"
echo "    Parar:  Ctrl+C  (infra: ./stop.sh)"
echo

exec ./mvnw -DskipTests compile quarkus:dev \
  -Dquarkus.kafka.devservices.enabled=false \
  -Dquarkus.datasource.devservices.enabled=false

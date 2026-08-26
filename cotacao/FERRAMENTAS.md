# Ferramentas locais — cotacao / evolucao-java

## Kafka UI (substitui Conduktor Desktop)

O **Conduktor Desktop foi descontinuado** (`access_denied: Desktop app has been sunset`).

Use a UI local:

```bash
cd /home/aurelio/FONTES/quarkus/evolucao-java/cotacao
./open-kafka-ui.sh
```

URL: **http://localhost:8088** — cluster `local` já vem configurado (sem login).

No IntelliJ: Run config **Kafka UI**.

## DBeaver (Postgres)

Pasta **Quarkus Evolucao Java**:

| Nome | Host | Porta | Database | User | Senha |
|------|------|-------|----------|------|-------|
| cotacao / quotationdb | localhost | 5432 | quotationdb | postgres | 1234 |
| proposta / proposaldb | localhost | 5432 | proposaldb | postgres | 1234 |
| report / reportdb | localhost | 5432 | reportdb | postgres | 1234 |

## Infra

```bash
./run-dev.sh   # Postgres + Kafka + Kafka UI + Quarkus
./stop.sh      # para containers
```

# Microservices — Quarkus, Kafka e PostgreSQL

Projeto de estudo/prática: arquitetura de microserviços com **Java 11+**, **Quarkus 2.x**, **Apache Kafka** e **PostgreSQL**.

## Serviços

| Módulo | Porta | Função |
|--------|-------|--------|
| `cotacao` | 8080 | Cotação de moeda + publicação no Kafka |
| `proposta` | 8091 | Propostas comerciais |
| `report` | 8081 | Relatórios / consumo Kafka |
| `gateway-bff` | — | BFF / agregação |

## Infra local (Docker)

Na pasta `cotacao/`:

```bash
docker compose up -d          # Postgres + Kafka + Kafka UI
./run-dev.sh                  # sobe o serviço cotacao (Quarkus dev)
./open-kafka-ui.sh            # UI Kafka em http://localhost:8088
./stop.sh                     # para containers
```

**Postgres:** `localhost:5432` — databases `quotationdb`, `proposaldb`, `reportdb` (user/senha: `postgres` / `1234`)

**Kafka:** `localhost:9092`

## Requisitos

- JDK **17** (Maven/Quarkus)
- Docker + Docker Compose
- Maven Wrapper incluído (`./mvnw`)

## IntelliJ

Run configurations em `cotacao/.idea/runConfigurations/` — ver `cotacao/INTELLIJ.md`.

## Autor

**Aurélio Maicá** — [github.com/amaica](https://github.com/amaica)

Baseado no curso *Microservices com Java, Quarkus e Kafka* (estrutura original do repositório de referência do instrutor).

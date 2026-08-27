# Quarkus Kafka Microservices — Mineradora Trade Platform

> **Study / portfolio project** — event-driven microservices with **Quarkus 2.x**, **CDI (Arc)**, **Kafka**, **OIDC**, **REST Reactive**, and **PostgreSQL**.

**Author:** [Aurélio Maicá](https://github.com/amaica) · **Stack signal for recruiters:** Java enterprise + messaging + security, not a CRUD toy.

---

## Why this repo stands out

This is a **multi-service trading pipeline** (mining commodity / FX quotation → proposal → opportunity report → BFF), wired like production systems:

| Concern | What you get in the code |
|---------|--------------------------|
| **CDI / Quarkus Arc** | `@ApplicationScoped`, `@Inject`, lifecycle beans across services |
| **REST Reactive (JAX-RS)** | `@Path`, Jackson, Resteasy Reactive |
| **REST Client** | `@RestClient` + MicroProfile client (AwesomeAPI FX + inter-service calls) |
| **Kafka messaging** | SmallRye Reactive Messaging — `@Channel` / `Emitter` (produce) + `@Incoming` (consume) |
| **Scheduling** | Quartz `@Scheduled` polling FX every 35s |
| **Persistence** | Hibernate ORM **Panache** + PostgreSQL (`@Transactional`) |
| **Security** | **OIDC** (Keycloak) + **token propagation** on BFF → downstream APIs |
| **Observability** | OpenTracing / Jaeger (`traceId` in logs) |
| **API docs** | OpenAPI / Swagger UI on the BFF |
| **Local infra** | Docker Compose: Postgres + Kafka + **Kafka UI** |

---

## Architecture (happy path)

```text
                 AwesomeAPI (USD/BRL)
                        │
                        ▼  @RestClient
┌──────────────┐   Kafka topic      ┌──────────────┐
│   cotacao    │ ──quotation──────► │    report    │──► opportunity DB
│  :8080       │                    │    :8081     │
│ Quartz 35s   │                    │ @Incoming    │
└──────────────┘                    └──────▲───────┘
                                           │ Kafka topic
┌──────────────┐   Kafka topic             │ proposal
│   proposta   │ ──proposal────────────────┘
│  :8091       │
│ OIDC + Panache│
└──────▲───────┘
       │ REST
┌──────┴───────┐
│ gateway-bff  │  :8095  ← front / tools
│ OIDC + OpenAPI│  token propagation to proposta/report
└──────────────┘
```

**Topics:** `quotation` · `proposal`  
**Databases:** `quotationdb` · `proposaldb` · `reportdb`

---

## Services

| Module | Port | Role |
|--------|------|------|
| `cotacao` | **8080** | Poll FX price, persist quotation, **publish Kafka** |
| `proposta` | **8091** | Trade proposals API, persist, **publish Kafka**, OIDC |
| `report` | **8081** | **Consume** Kafka (proposal + quotation), build opportunities |
| `gateway-bff` | **8095** | BFF: aggregate APIs, OIDC, token propagation, Swagger |

---

## Tech radar (extensions)

- `quarkus-arc` — **CDI**
- `quarkus-resteasy-reactive` / `-jackson`
- `quarkus-rest-client-reactive-jackson`
- `quarkus-smallrye-reactive-messaging-kafka`
- `quarkus-hibernate-orm-panache` + `quarkus-jdbc-postgresql`
- `quarkus-quartz`
- `quarkus-oidc` + `quarkus-oidc-token-propagation-reactive`
- `quarkus-smallrye-opentracing`
- `quarkus-smallrye-openapi` (BFF)

---

## Quick start (local)

**Requirements:** JDK **17**, Docker Compose, Maven Wrapper (`./mvnw`).

```bash
# 1) Infra (Postgres + Kafka + Kafka UI)
cd cotacao
docker compose up -d
./open-kafka-ui.sh          # http://localhost:8088

# 2) App (example: cotacao)
./run-dev.sh                # http://localhost:8080/q/dev/
```

| Resource | URL / connection |
|----------|------------------|
| Kafka UI | http://localhost:8088 |
| Cotacao Dev UI | http://localhost:8080/q/dev/ |
| BFF Swagger | http://localhost:8095/q/swagger-ui/ (with service up) |
| Postgres | `localhost:5432` — user `postgres` / `1234` |
| Kafka | `localhost:9092` |

Stop infra: `./stop.sh`

> **OIDC / Keycloak** (`localhost:8180`) is configured in `proposta`, `report`, and `gateway-bff`. Bring Keycloak up (realm file `quarkus-realm.json`) when exercising secured endpoints.

---

## IntelliJ — one window, all services

**You do NOT need one IntelliJ per service.**

1. Open the **parent folder** once: `evolucao-java` (or this repo root).
2. Import as **Maven** (all `pom.xml` modules appear).
3. Create **4 Maven Run Configurations** (`quarkus:dev`), each with **Working directory** = the module folder and its HTTP port already set in `application.properties`.
4. Run them together: **Run** → **Run…** / allow multiple instances (or a **Compound** run config).

| Config name | Working directory | Goals |
|-------------|-------------------|-------|
| Cotacao Dev | `…/cotacao` | `-DskipTests compile quarkus:dev -Dquarkus.kafka.devservices.enabled=false -Dquarkus.datasource.devservices.enabled=false` |
| Proposta Dev | `…/proposta` | same pattern |
| Report Dev | `…/report` | same pattern |
| Gateway BFF Dev | `…/gateway-bff` | same pattern |

Infra first: `docker compose up -d` in `cotacao/` (or Run config **Infra UP**).

JDK: **Project SDK = 17** (never SIGAA’s JDK 7).

Details: `cotacao/INTELLIJ.md`.

---

## What to inspect in a hiring review (10 min)

1. `cotacao/.../QuotationScheduler` + `KafkaEvents` — schedule → CDI service → Kafka `Emitter`
2. `report/.../KafkaEvent` — `@Incoming` consumers + transactional persistence
3. `gateway-bff/.../ProposalRestClient` — OIDC token propagation to downstream
4. `docker-compose.yml` — local Kafka/Postgres/UI without Quarkus Dev Services guesswork

---

## License / origin

Portfolio study project by **Aurélio Maicá**.  
Structure inspired by the Udemy course *Microservices with Java, Quarkus and Kafka* (instructor reference repo); local infra, Kafka UI, and run scripts extended for day-to-day development.

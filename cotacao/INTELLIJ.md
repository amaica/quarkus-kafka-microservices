# IntelliJ — rodar os microservices (uma janela só)

## Resposta curta

**Não.** Não abre um IntelliJ por projeto.

Abra **uma vez** a pasta pai:

`/home/aurelio/FONTES/quarkus/evolucao-java`

(ou o clone do portfolio `quarkus-kafka-microservices`)

Cada serviço (`cotacao`, `proposta`, `report`, `gateway-bff`) é um módulo Maven. Você sobe **várias Run Configurations** na mesma IDE.

---

## Passo a passo

### 1. Abrir o monorepo

`File` → `Open` → selecione **`evolucao-java`** (não só `cotacao`).

Confirme que o IntelliJ enxerga os 4 `pom.xml` (Maven tool window).

### 2. JDK 17

`File` → `Project Structure` → **Project SDK = 17**

`Settings` → `Build Tools` → `Maven` → `Runner` → JRE = Project / 17

### 3. Infra (uma vez)

No terminal do IntelliJ ou Run config:

```bash
cd cotacao
docker compose up -d
```

Kafka UI: http://localhost:8088

### 4. Quatro configs Maven (`quarkus:dev`)

`Run` → `Edit Configurations…` → `+` → **Maven**

Para **cada** serviço:

| Campo | Valor |
|-------|--------|
| Name | `Cotacao Dev` / `Proposta Dev` / `Report Dev` / `Gateway BFF Dev` |
| Working directory | pasta do módulo (`…/cotacao`, `…/proposta`, …) |
| Command line / Goals | `-DskipTests compile quarkus:dev -Dquarkus.kafka.devservices.enabled=false -Dquarkus.datasource.devservices.enabled=false` |

Portas já definidas no `application.properties`:

| Serviço | Porta |
|---------|-------|
| cotacao | 8080 |
| report | 8081 |
| proposta | 8091 |
| gateway-bff | 8095 |

### 5. Rodar vários ao mesmo tempo

- Selecione uma config → ▶  
- Sem parar, selecione outra → ▶ de novo  
- Ou crie um **Compound**: `+` → **Compound** → marque as 4 configs → um ▶ sobe tudo

Para **parar**: ■ na config correspondente (ou Stop All).

### 6. OIDC (Keycloak)

`proposta`, `report` e `gateway-bff` apontam para `http://localhost:8180` (realm em `quarkus-realm.json`).  
Sem Keycloak, endpoints públicos/dev podem falhar auth — suba Keycloak quando for testar o fluxo seguro.

---

## Configs já prontas (só cotacao)

Em `cotacao/.idea/runConfigurations/` há atalhos de infra + Cotacao Dev + Kafka UI.  
Para os outros módulos, repita o padrão Maven acima (ou copie a config e mude o Working directory).

---

## Checklist se der erro

| Sintoma | Ação |
|---------|------|
| Porta em uso | ■ no outro `quarkus:dev` / `fuser -k 8080/tcp` |
| Kafka / DB | `docker compose ps` em `cotacao/` |
| Dev Services tentando Docker | flags `-Dquarkus.kafka.devservices.enabled=false` etc. |
| JDK errado | Project SDK 17, não 1.7 |

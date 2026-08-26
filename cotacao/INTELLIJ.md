# IntelliJ — iniciar / parar o cotacao

No canto superior direito do IntelliJ (barra de Run), escolha a configuração e use ▶ / ■.

## Configurações prontas

| Nome | O que faz |
|------|-----------|
| **Infra: Postgres+Kafka UP** | Sobe Docker (Postgres + Kafka) |
| **Cotacao: Quarkus Dev** | Sobe a aplicação (dev mode) |
| **Infra: Postgres+Kafka DOWN** | Para Postgres + Kafka |
| **Kafka UI** | Abre a UI do Kafka no browser (http://localhost:8088) |

## Ordem usual

1. Selecione **Infra: Postgres+Kafka UP** → ▶ (só na primeira vez / se parou a infra)
2. Selecione **Cotacao: Quarkus Dev** → ▶
3. App: http://localhost:8080/q/dev/
4. Para parar o app: ■ (Stop) na mesma config **Cotacao: Quarkus Dev**
5. Para parar a infra: **Infra: Postgres+Kafka DOWN** → ▶

## Se a lista de configs não aparecer

1. `File` → `Invalidate Caches` **não** precisa
2. Clique no seletor de Run → **Edit Configurations…** e confira se estão lá
3. Ou: feche e reabra o projeto `cotacao`

## JDK do projeto

Tem que ser **17** (ou 21), **nunca** o JDK 7 do SIGAA.

`File` → `Project Structure` → **Project SDK** = 17

`Settings` → `Build, Execution, Deployment` → `Build Tools` → `Maven` → `Runner` → **JRE** = Same as project / 17

# Guardrails e Rules - POC Bradesco

Esta pasta centraliza as regras de operacao da POC.

## Arquivos

- `GR-01-qa-master-reversa.mdc` - engenharia reversa e plano de testes
- `GR-02-gherkinflow-output.mdc` - formato padrao de saida BDD
- `GR-03-dataforge-geracao.mdc` - geracao de massa por cenario
- `GR-04-dataforge-brasil-realista.mdc` - validacao de dados brasileiros
- `GR-05-playwright-logs-html.mdc` - logs e evidencia em HTML

## Fontes de referencia usadas para este kit

- `.cursor/rules/pre-sales-demo-01-gherkin.mdc`
- `.cursor/rules/gherkinflow-output-format.mdc`
- `.cursor/rules/pre-sales-demo-02-dataforge.mdc`
- `.cursor/rules/dataforge-dados-realistas-brasil.mdc`
- `.cursor/rules/pre-sales-demo-03-automacao-logs.mdc`

## Como usar

1. Ative as regras conforme a etapa (QA Master -> GherkinFlow -> DataForge -> Execucao).
2. Nao pule guardrail entre etapas.
3. Gere sempre output em HTML para consumo executivo.

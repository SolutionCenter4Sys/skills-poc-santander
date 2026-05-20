# POC Bradesco - Kit BMAD QA

Kit operacional para demonstrar agentes BMAD de QA em paralelo, com divisao por partes do codigo e outputs rastreaveis em HTML.

## Objetivo da POC

Demonstrar para o Bradesco um fluxo de engenharia reversa e qualidade orientado por agentes:

1. **QA Master** le o codigo-fonte e gera artefatos de engenharia reversa em HTML.
2. **QA Master** gera plano de testes orientado a risco.
3. **GherkinFlow** converte o plano para cenarios BDD padronizados.
4. **DataForge** gera massa de dados por cenario para automacao.

## Estrutura desta pasta

```text
POC-BRADESCO-QA/
  README.md
  01-plano-de-trabalho.md
  02-tutorial-instalacao-e-execucao.md
  03-divisao-qa-por-dominio.md
  agentes/
    qa-master.md
    gherkinflow.md
    dataforge.md
  guardrails-rules/
    README.md
    GR-01-qa-master-reversa.mdc
    GR-02-gherkinflow-output.mdc
    GR-03-dataforge-geracao.mdc
    GR-04-dataforge-brasil-realista.mdc
    GR-05-playwright-logs-html.mdc
  modelos-output/
    01-engenharia-reversa-template.html
    02-plano-testes-template.html
    03-gherkin-cenarios-template.html
    04-dataforge-template.html
  tools/
    README.md
    export-gherkin-excel.ps1
```

## Principais artefatos de engenharia reversa (QA Master)

Ao ler codigo-fonte de forma estruturada, os artefatos mais importantes sao:

1. **Mapa funcional** (modulos, telas, jornadas, perfis, permissoes)
2. **Mapa tecnico** (componentes, APIs, contratos, validacoes, estados de erro)
3. **Matriz de risco** (impacto x probabilidade x prioridade)
4. **Catalogo de cenarios candidatos** (positivo, negativo, regressivo, edge)
5. **Rastreabilidade tecnica** (cenario -> arquivo/função/endpoint)
6. **Lacunas de teste** (o que existe no codigo e ainda nao esta coberto)

## Ordem recomendada de execucao

1. Ler `02-tutorial-instalacao-e-execucao.md`
2. Definir dono por parte do sistema em `03-divisao-qa-por-dominio.md`
3. Executar QA Master por fatia de codigo
4. Consolidar o plano de testes
5. Rodar GherkinFlow com base no plano
6. Rodar DataForge com base no Gherkin
7. Exibir os HTMLs de saida na demonstracao

## Output Gherkin em Excel (formato identico ao modelo)

Para garantir o mesmo layout do arquivo de referencia `Gherkin_Cenarios_Next.xlsx`, usar o exportador:

```powershell
powershell -ExecutionPolicy Bypass -File "frontend\DEMO\POC-BRADESCO-QA\tools\export-gherkin-excel.ps1" `
  -InputMarkdownPath "frontend\DEMO\cenarios-bdd\REEMBOLSO-BDD-v10.md" `
  -TemplateXlsxPath "C:\Users\LetíciaGonçalvesdeOl\Downloads\Gherkin_Cenarios_Next.xlsx" `
  -OutputXlsxPath "frontend\DEMO\cenarios-bdd\REEMBOLSO-BDD-v10.xlsx"
```

Esse fluxo preserva colunas, linhas, estilo e formatacao do template por copia direta do modelo.

## KPIs recomendados para a apresentacao

- Cobertura de rastreabilidade (%)
- Cobertura de risco alto (%)
- Prontidao para automacao (%)
- Cobertura de massa de dados (%)
- Distribuicao de cenarios por tipo (positivo, negativo, regressivo, edge)

## Observacao importante sobre o modelo XLSX

Foi prevista a aderencia ao modelo `Gherkin_Cenarios_Next.xlsx`. Como o arquivo XLSX nao e parseado automaticamente pelo fluxo de leitura textual, mantenha esse arquivo como referencia visual e alinhe as colunas no template:

- `modelos-output/03-gherkin-cenarios-template.html`

Se o time quiser, a partir desse template HTML pode exportar para XLSX com o mesmo layout.

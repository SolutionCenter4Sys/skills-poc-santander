# Tutorial - Instalacao e Execucao (BMAD QA)

## 1) Pre-requisitos

- Node.js e npm instalados
- Projeto clonado localmente
- Cursor com suporte a agents e regras
- Acesso aos arquivos `.cursor/skills` e `.cursor/rules`
- Microsoft Excel instalado (necessario para exportacao `.xlsx` com formato identico ao template)

## 2) Setup inicial

Na raiz de `fourmakers-v2-develop`:

```bash
npm install
```

No template de automacao:

```bash
npm --prefix frontend/playwright-automation-template install
npm --prefix frontend/playwright-automation-template exec playwright install chromium
```

## 3) Variaveis de ambiente

Criar/validar `frontend/.env.local`:

```env
VITE_API_PROXY_TARGET=https://spw.app.foursys.com/backoffice-rf-hom
VITE_API_FOURMAKERS_URL=
```

## 4) Validacao rapida do ambiente

```bash
npm --prefix frontend/playwright-automation-template run test:solution-center:smoke
```

Esperado: smoke de autenticacao sem falhas.

## 5) Como executar por etapa (POC Bradesco)

### Etapa A - Engenharia reversa com QA Master

1. Abrir `agentes/qa-master.md`
2. Copiar o prompt base
3. Informar o dominio do codigo que cada QA vai cobrir
4. Gerar output em HTML usando `modelos-output/01-engenharia-reversa-template.html`

### Etapa B - Plano de testes com QA Master

1. Ainda no QA Master, gerar plano com risco/prioridade
2. Usar `modelos-output/02-plano-testes-template.html`

### Etapa C - GherkinFlow

1. Abrir `agentes/gherkinflow.md`
2. Converter plano em cenarios BDD rastreaveis
3. Seguir formato fixo no `modelos-output/03-gherkin-cenarios-template.html`
4. Alinhar colunas com o arquivo de referencia `Gherkin_Cenarios_Next.xlsx`
5. Gerar output em Excel com o mesmo formato do template:

```powershell
powershell -ExecutionPolicy Bypass -File "frontend\DEMO\POC-BRADESCO-QA\tools\export-gherkin-excel.ps1" `
  -InputMarkdownPath "frontend\DEMO\cenarios-bdd\REEMBOLSO-BDD-v10.md" `
  -TemplateXlsxPath "C:\Users\LetíciaGonçalvesdeOl\Downloads\Gherkin_Cenarios_Next.xlsx" `
  -OutputXlsxPath "frontend\DEMO\cenarios-bdd\REEMBOLSO-BDD-v10.xlsx"
```

### Etapa D - DataForge

1. Abrir `agentes/dataforge.md`
2. Gerar massa por cenario (valida/invalida/limite/nula)
3. Usar `modelos-output/04-dataforge-template.html`

## 6) Regras e guardrails

Todos os agentes devem seguir as regras da pasta:

- `guardrails-rules/`

## 7) Entrega esperada para demo executiva

- 1 HTML de engenharia reversa por dominio de QA
- 1 HTML consolidado de plano de testes
- 1 HTML consolidado de cenarios Gherkin
- 1 XLSX consolidado de cenarios Gherkin (template oficial)
- 1 HTML consolidado de massa DataForge
- evidencias de rastreabilidade (ID do cenario -> referencia tecnica)

KPIs minimos em todos os HTMLs:

- cobertura de rastreabilidade
- cobertura de risco alto
- prontidao para automacao
- cobertura de massa por cenario

# Tools - POC Bradesco QA

## Exportador de Gherkin para Excel

Arquivo:

- `export-gherkin-excel.ps1`

Objetivo:

- gerar `.xlsx` no mesmo formato do template `Gherkin_Cenarios_Next.xlsx`
- preservar estrutura visual (abas, colunas, estilos) por copia direta do modelo

Uso:

```powershell
powershell -ExecutionPolicy Bypass -File "frontend\DEMO\POC-BRADESCO-QA\tools\export-gherkin-excel.ps1" `
  -InputMarkdownPath "frontend\DEMO\cenarios-bdd\REEMBOLSO-BDD-v10.md" `
  -TemplateXlsxPath "C:\Users\LetíciaGonçalvesdeOl\Downloads\Gherkin_Cenarios_Next.xlsx" `
  -OutputXlsxPath "frontend\DEMO\cenarios-bdd\REEMBOLSO-BDD-v10.xlsx"
```

Requisitos:

- Windows + Microsoft Excel instalado (automacao COM)
- Template `.xlsx` acessivel no caminho informado

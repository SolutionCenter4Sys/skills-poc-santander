# Divisao de QA por dominio - POC Bradesco

## Modelo de squad sugerido

- **QA-1 (Jornada principal):** fluxo ponta a ponta de negocio
- **QA-2 (Permissoes e perfis):** acesso, papeis e controles
- **QA-3 (Validacoes):** campos obrigatorios, limites, mensagens de erro
- **QA-4 (Integracoes):** APIs, contratos, estados de falha
- **QA-5 (Regressao):** comportamentos criticos e nao regressao

## Quadro de atribuicao

| QA | Dominio | Entradas | Saidas obrigatorias |
|---|---|---|---|
| QA-1 | Jornada principal | telas + casos de uso | `ENG-REV-JORNADA-v1.html`, `TEST-PLAN-JORNADA-v1.html` |
| QA-2 | Perfis e permissoes | regras de acesso + perfil | `ENG-REV-PERFIS-v1.html`, `TEST-PLAN-PERFIS-v1.html` |
| QA-3 | Validacoes | formularios + regras | `ENG-REV-VALIDACOES-v1.html`, `TEST-PLAN-VALIDACOES-v1.html` |
| QA-4 | APIs e erros | endpoints + contratos | `ENG-REV-APIS-v1.html`, `TEST-PLAN-APIS-v1.html` |
| QA-5 | Regressao | fluxos historicos criticos | `ENG-REV-REGRESSAO-v1.html`, `TEST-PLAN-REGRESSAO-v1.html` |

## Regra de rastreabilidade

Cada QA deve manter:

- ID unico por cenario (ex.: `P-01`, `V-07`, `A-03`)
- referencia tecnica por cenario (`arquivo`, `funcao`, `endpoint`)
- prioridade por risco (`Alta`, `Media`, `Baixa`)

## Consolidacao final

O lider QA consolida os arquivos de todos os dominios em:

- `TEST-PLAN-CONSOLIDADO-v1.html`
- `GHERKIN-CENARIOS-CONSOLIDADO-v1.html`
- `DATAFORGE-CONSOLIDADO-v1.html`

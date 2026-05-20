# Plano de Trabalho - POC Bradesco (BMAD QA)

## Visao geral

Objetivo: executar uma POC colaborativa com varios QAs, cada um responsavel por uma parte do codigo, demonstrando agentes BMAD e resultados em HTML.

## Fases

### Fase 0 - Preparacao (D0)

- Confirmar ambiente local e acessos
- Validar instalacao BMAD e regras
- Definir escopo da POC (modulos e limites)
- Definir criterios de aceite da demonstracao

### Fase 1 - Engenharia reversa por dominio (D1-D2)

Cada QA executa o QA Master na sua fatia de codigo e gera:

- `ENG-REV-[DOMINIO]-v1.html`
- `TEST-PLAN-[DOMINIO]-v1.html`

Entregas minimas por dominio:

- jornadas principais
- regras de negocio
- contratos de API
- validacoes e erros
- matriz de riscos

### Fase 2 - Consolidacao do plano de testes (D3)

- Unificar saidas por dominio
- Remover duplicidades de cenarios
- Priorizar por risco
- Publicar plano consolidado

Artefatos:

- `TEST-PLAN-CONSOLIDADO-v1.html`
- `TEST-PLAN-CONSOLIDADO-v1.md`

### Fase 3 - GherkinFlow (D4)

- Converter cenarios priorizados em BDD estruturado
- Manter IDs rastreaveis por dominio
- Validar aderencia ao formato padrao

Artefatos:

- `GHERKIN-CENARIOS-CONSOLIDADO-v1.html`
- `GHERKIN-CENARIOS-CONSOLIDADO-v1.md`

### Fase 4 - DataForge (D5)

- Gerar massa valida, invalida e de limite por cenario
- Garantir dados brasileiros realistas
- Mapear pre-condicoes por perfil/ambiente

Artefatos:

- `DATAFORGE-CONSOLIDADO-v1.html`
- `DATAFORGE-CONSOLIDADO-v1.js` (ou `.ts`)

### Fase 5 - Dry run da demo (D6)

- Simular roteiro completo ponta a ponta
- Ajustar gaps de rastreabilidade
- Preparar narrativa da apresentacao

## RACI simplificado

- **Lider QA POC:** consolidacao, gate de qualidade, aprovacao final
- **QAs de dominio:** engenharia reversa + plano por modulo
- **Owner GherkinFlow:** padronizacao BDD
- **Owner DataForge:** massa de dados e realismo
- **Apoio Tech:** setup, execucao e evidencias

## Gates obrigatorios

- Gate 1: todos os dominios com engenharia reversa publicada
- Gate 2: plano consolidado aprovado
- Gate 3: gherkin validado com IDs consistentes
- Gate 4: massa de dados completa e realista
- Gate 5: dry run aprovado para apresentacao executiva

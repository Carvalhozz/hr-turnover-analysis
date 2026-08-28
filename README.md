# Análise de Turnover em RH — Onde Priorizar Retenção Primeiro

Projeto de análise de dados ponta a ponta: modelagem em SQL, análise exploratória com queries e window functions, e dashboard interativo em Power BI, respondendo a uma pergunta real de negócio de RH.

## O problema

**Quais fatores mais influenciam o turnover de funcionários, e onde a empresa deveria priorizar ações de retenção primeiro?**

Turnover não é só uma métrica de RH — tem custo direto (recrutamento, treinamento, produtividade perdida). Neste projeto, tratei o dataset como se fosse uma consultoria real: entender o problema, modelar os dados, analisar e recomendar ações.

## Principais achados

| Achado | Dado |
|---|---|
| Taxa de turnover geral | 16,1% (237 de 1.470 funcionários) |
| Custo estimado de reposição | ~US$ 13,6 milhões/ano (50%-150% do salário anual por saída) |
| Maior risco isolado | Hora extra quase triplica a chance de saída (30,5% vs 10,4%) |
| Pior combinação | Sales Representative **com** hora extra: 66,7% de turnover |
| Segunda pior combinação | Laboratory Technician **com** hora extra: 50,0% de turnover |
| Risco de onboarding | Funcionários com 0-1 ano de casa: ~35% de turnover, caindo para ~11% após 7+ anos |

## Recomendações

1. **Revisar a carga de hora extra em Sales Representative e Laboratory Technician** — são os dois cargos onde a combinação de hora extra + função dispara o turnover muito acima da média geral.
2. **Investir em onboarding estruturado no primeiro ano** — a maior queda de risco acontece logo nos primeiros anos de casa, sugerindo que o problema está mais em adaptação do que em fatores de longo prazo.
3. **Revisar política salarial no quartil mais baixo**, combinada com pesquisa de satisfação — a saída se concentra onde salário baixo e insatisfação aparecem juntos.

## Metodologia e stack

- **Dataset**: [IBM HR Analytics Employee Attrition](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset) (1.470 funcionários)
- **Modelagem**: esquema estrela em SQLite — 1 tabela fato (`fact_employee`) + 3 dimensões (`dim_department`, `dim_jobrole`, `dim_educationfield`)
- **Análise exploratória**: SQL com JOINs, CTEs, window functions (`RANK`, `NTILE`, `PARTITION BY`) — ver [`queries.sql`](./queries.sql)
- **Dashboard**: Power BI, com relacionamentos modelados manualmente, medidas DAX (`CALCULATE`, `DIVIDE`, `SWITCH`) e formatação condicional

## Estrutura do repositório

```
├── fact_employee.csv          # tabela fato (1 linha por funcionário)
├── dim_department.csv         # dimensão de departamento
├── dim_jobrole.csv            # dimensão de cargo
├── dim_educationfield.csv     # dimensão de área de formação
├── hr_analytics.db            # banco SQLite com o schema completo
├── queries.sql                # queries exploratórias comentadas
└── screenshots/                # imagens do dashboard final
```

## Dashboard

![Dashboard de Turnover](./screenshots/dashboard_completo.png)

*(adicione aqui o print do dashboard final)*

## Como reproduzir

1. Importe os 4 CSVs no Power BI (Obter Dados → Texto/CSV)
2. Crie os relacionamentos: `fact_employee[DepartmentID/JobRoleID/EducationFieldID]` → respectivas dimensões (muitos-para-um, filtro único)
3. Rode as queries de `queries.sql` no SQLite (`hr_analytics.db`) para reproduzir a análise exploratória
4. Recrie as medidas DAX: Taxa Turnover, Custo Estimado, Funcionários Ativos

---
*Projeto desenvolvido por Pedro Henrique como parte de portfólio de Análise de Dados.*

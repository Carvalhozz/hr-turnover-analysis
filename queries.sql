-- ============================================================
-- ANÁLISE EXPLORATÓRIA: TURNOVER EM RH
-- Schema: fact_employee + dim_department + dim_jobrole + dim_educationfield
-- ============================================================

-- 1) Taxa de turnover geral e por departamento (JOIN simples)
SELECT
    d.DepartmentName,
    COUNT(*) AS total_funcionarios,
    SUM(f.Attrition) AS saidas,
    ROUND(100.0 * SUM(f.Attrition) / COUNT(*), 1) AS taxa_turnover_pct
FROM fact_employee f
JOIN dim_department d ON f.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentName
ORDER BY taxa_turnover_pct DESC;


-- 2) Turnover por cargo, ranqueado (JOIN + window function)
SELECT
    j.JobRoleName,
    COUNT(*) AS total,
    SUM(f.Attrition) AS saidas,
    ROUND(100.0 * SUM(f.Attrition) / COUNT(*), 1) AS taxa_turnover_pct,
    RANK() OVER (ORDER BY 100.0 * SUM(f.Attrition) / COUNT(*) DESC) AS ranking_risco
FROM fact_employee f
JOIN dim_jobrole j ON f.JobRoleID = j.JobRoleID
GROUP BY j.JobRoleName
ORDER BY ranking_risco;


-- 3) Hora extra x turnover, com risco relativo (multiplicador)
--    CTE para calcular a taxa base e comparar
WITH taxa_por_grupo AS (
    SELECT
        OverTime,
        COUNT(*) AS total,
        SUM(Attrition) AS saidas,
        1.0 * SUM(Attrition) / COUNT(*) AS taxa
    FROM fact_employee
    GROUP BY OverTime
)
SELECT
    OverTime,
    total,
    saidas,
    ROUND(taxa * 100, 1) AS taxa_turnover_pct,
    ROUND(taxa / (SELECT taxa FROM taxa_por_grupo WHERE OverTime = 'No'), 2) AS risco_relativo
FROM taxa_por_grupo;


-- 4) Turnover por quartil salarial (NTILE window function)
WITH quartis AS (
    SELECT *,
        NTILE(4) OVER (ORDER BY MonthlyIncome) AS quartil_salarial
    FROM fact_employee
)
SELECT
    quartil_salarial,
    MIN(MonthlyIncome) AS salario_min,
    MAX(MonthlyIncome) AS salario_max,
    COUNT(*) AS total,
    SUM(Attrition) AS saidas,
    ROUND(100.0 * SUM(Attrition) / COUNT(*), 1) AS taxa_turnover_pct
FROM quartis
GROUP BY quartil_salarial
ORDER BY quartil_salarial;


-- 5) Comparação individual x média do departamento (window function PARTITION BY)
--    Útil pra achar funcionários "fora da curva" dentro do próprio depto
SELECT
    f.EmployeeNumber,
    d.DepartmentName,
    f.MonthlyIncome,
    ROUND(AVG(f.MonthlyIncome) OVER (PARTITION BY d.DepartmentName), 0) AS media_salarial_depto,
    ROUND(f.MonthlyIncome - AVG(f.MonthlyIncome) OVER (PARTITION BY d.DepartmentName), 0) AS diferenca_da_media,
    f.Attrition
FROM fact_employee f
JOIN dim_department d ON f.DepartmentID = d.DepartmentID
WHERE f.Attrition = 1
ORDER BY diferenca_da_media ASC
LIMIT 15;


-- 6) Estimativa de custo de turnover por departamento
--    (benchmark: 100% do salário anual médio de quem saiu = custo de reposição)
SELECT
    d.DepartmentName,
    SUM(f.Attrition) AS saidas,
    ROUND(AVG(CASE WHEN f.Attrition = 1 THEN f.MonthlyIncome END) * 12, 0) AS salario_anual_medio_quem_saiu,
    ROUND(SUM(f.Attrition) * AVG(CASE WHEN f.Attrition = 1 THEN f.MonthlyIncome END) * 12, 0) AS custo_estimado_total
FROM fact_employee f
JOIN dim_department d ON f.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentName
ORDER BY custo_estimado_total DESC;


-- 7) Tempo até a saída: funcionários com pouco tempo de casa saem mais?
SELECT
    CASE
        WHEN YearsAtCompany <= 1 THEN '0-1 ano'
        WHEN YearsAtCompany <= 3 THEN '2-3 anos'
        WHEN YearsAtCompany <= 6 THEN '4-6 anos'
        ELSE '7+ anos'
    END AS faixa_tempo_casa,
    COUNT(*) AS total,
    SUM(Attrition) AS saidas,
    ROUND(100.0 * SUM(Attrition) / COUNT(*), 1) AS taxa_turnover_pct
FROM fact_employee
GROUP BY faixa_tempo_casa
ORDER BY MIN(YearsAtCompany);

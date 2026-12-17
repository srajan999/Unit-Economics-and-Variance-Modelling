-- ============================================================
-- FINANCIAL PERFORMANCE & UNIT ECONOMICS — SQL ANALYSIS
-- Replicates the Excel model's P&L, unit economics, and variance
-- logic in SQL, so the financial model can be reproduced from
-- the raw driver data alone (financial_actuals, budget_plan).
-- Techniques: CTEs, window functions (LAG, running SUM),
-- derived-metric views, budget-variance joins.
-- ============================================================

-- ------------------------------------------------------------
-- 1. MONTHLY P&L — revenue, COGS, gross profit, EBITDA
--    derived entirely from the raw driver table
-- ------------------------------------------------------------
DROP VIEW IF EXISTS vw_monthly_pnl;
CREATE VIEW vw_monthly_pnl AS
SELECT
    month_index,
    month,
    ending_customers,
    arpu,
    ROUND(ending_customers * arpu, 2)                              AS revenue,
    ROUND(ending_customers * arpu * cogs_pct, 2)                   AS cogs,
    ROUND(ending_customers * arpu * (1 - cogs_pct), 2)             AS gross_profit,
    ROUND((1 - cogs_pct), 4)                                       AS gross_margin_pct,
    marketing_spend,
    rnd_cost,
    gna_cost,
    ROUND(marketing_spend + rnd_cost + gna_cost, 2)                AS total_opex,
    ROUND(
        ending_customers * arpu * (1 - cogs_pct)
        - (marketing_spend + rnd_cost + gna_cost), 2
    )                                                               AS ebitda
FROM financial_actuals;

-- ------------------------------------------------------------
-- 2. EBITDA MARGIN + RUNNING TOTAL + MoM GROWTH (window functions)
-- ------------------------------------------------------------
DROP VIEW IF EXISTS vw_pnl_trend;
CREATE VIEW vw_pnl_trend AS
SELECT
    month_index,
    month,
    revenue,
    ebitda,
    ROUND(100.0 * ebitda / NULLIF(revenue, 0), 1)                  AS ebitda_margin_pct,
    ROUND(SUM(revenue) OVER (ORDER BY month_index
          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2)     AS running_total_revenue,
    LAG(revenue) OVER (ORDER BY month_index)                        AS prev_month_revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month_index))
          / NULLIF(LAG(revenue) OVER (ORDER BY month_index), 0), 1) AS mom_growth_pct
FROM vw_monthly_pnl
ORDER BY month_index;

-- ------------------------------------------------------------
-- 3. UNIT ECONOMICS — CAC, LTV, LTV:CAC ratio, CAC payback
-- ------------------------------------------------------------
DROP VIEW IF EXISTS vw_unit_economics;
CREATE VIEW vw_unit_economics AS
SELECT
    a.month_index,
    a.month,
    a.new_customers,
    a.churn_rate,
    a.marketing_spend,
    ROUND(a.marketing_spend / NULLIF(a.new_customers, 0), 2)                       AS cac,
    ROUND(a.arpu * p.gross_margin_pct / NULLIF(a.churn_rate, 0), 2)                AS ltv,
    ROUND(
        (a.arpu * p.gross_margin_pct / NULLIF(a.churn_rate, 0))
        / NULLIF(a.marketing_spend / NULLIF(a.new_customers, 0), 0), 2
    )                                                                              AS ltv_cac_ratio,
    ROUND(
        (a.marketing_spend / NULLIF(a.new_customers, 0))
        / NULLIF(a.arpu * p.gross_margin_pct, 0), 2
    )                                                                              AS cac_payback_months
FROM financial_actuals a
JOIN vw_monthly_pnl p ON a.month_index = p.month_index
ORDER BY a.month_index;

-- ------------------------------------------------------------
-- 4. BUDGET VS ACTUAL — join actuals to plan, compute variance
--    and an automated flag (mirrors the Excel conditional formatting)
-- ------------------------------------------------------------
DROP VIEW IF EXISTS vw_budget_variance;
CREATE VIEW vw_budget_variance AS
SELECT
    p.month_index,
    p.month,
    p.revenue         AS actual_revenue,
    b.budget_revenue,
    ROUND(p.revenue - b.budget_revenue, 2)                                    AS revenue_variance,
    ROUND(100.0 * (p.revenue - b.budget_revenue) / NULLIF(b.budget_revenue,0),1) AS revenue_variance_pct,
    CASE
        WHEN (p.revenue - b.budget_revenue) / NULLIF(b.budget_revenue,0) >= 0.05 THEN 'Over Plan'
        WHEN (p.revenue - b.budget_revenue) / NULLIF(b.budget_revenue,0) <= -0.05 THEN 'Under Plan'
        ELSE 'On Track'
    END AS revenue_flag,
    p.ebitda          AS actual_ebitda,
    b.budget_ebitda,
    ROUND(p.ebitda - b.budget_ebitda, 2)                                     AS ebitda_variance,
    ROUND(100.0 * (p.ebitda - b.budget_ebitda) / NULLIF(ABS(b.budget_ebitda),0),1) AS ebitda_variance_pct
FROM vw_monthly_pnl p
JOIN budget_plan b ON p.month_index = b.month_index
ORDER BY p.month_index;

-- ------------------------------------------------------------
-- 5. HEADLINE SUMMARY: first vs last month, the core case-study finding
-- ------------------------------------------------------------
SELECT
    'First Month' AS period, month, revenue, ebitda,
    ROUND(100.0*ebitda/revenue,1) AS ebitda_margin_pct
FROM vw_monthly_pnl WHERE month_index = 1
UNION ALL
SELECT
    'Last Month', month, revenue, ebitda,
    ROUND(100.0*ebitda/revenue,1)
FROM vw_monthly_pnl WHERE month_index = (SELECT MAX(month_index) FROM vw_monthly_pnl);

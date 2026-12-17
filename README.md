# Financial Performance and Unit Economics Model

**A driver-based monthly P&L and unit-economics model** for a simulated subscription business: CAC, LTV, LTV:CAC, contribution margin, EBITDA, break-even volume, budget-versus-actual variance and scenarios. Built with native Excel formulas, with a SQL replica and a Power BI report.

> **Data note.** The 24-month dataset is synthetic but internally consistent: a subscription business starting at 2,000 customers, ARPU of about Rs. 499 with slow upsell, monthly churn between about 4.4% and 6.0%, and CAC drifting upward over time. Absolute figures are illustrative. The modelling technique is the point.

![Power BI dashboard](images/powerbi-dashboard.png)

## What the model shows

| Measure | Month 1 (Jan 2022) | Month 24 (Dec 2023) |
|---|---|---|
| Ending customers | 2,557 | 12,028 |
| ARPU | Rs. 499 | Rs. 545 |
| Monthly revenue | Rs. 12.8L | Rs. 65.6L |
| EBITDA margin | 22.1% | 52.7% |
| CAC | Rs. 531 | Rs. 703 |
| LTV:CAC | 13.4x | 9.6x |

Total revenue over the 24 months is Rs. 101.1M.

1. **Margin expansion hid weaker acquisition economics.** EBITDA margin more than doubled while LTV:CAC fell, because CAC rose about 32% and ARPU grew only about 9%. Profit per customer looks healthy while each new customer is worth less than before.
2. **Beating budget every month points to a budget problem.** Actual revenue beat budget in all 24 months, by +8.8% in month 1, about +37% by month 12 and a peak near +38% in month 14. The budget assumed 350 net new customers a month in a straight line, while the business compounded.
3. **Resilient, with a trend to watch.** At month-24 unit economics, break-even is 875 customers against an actual base of 12,028. Scenario LTV:CAC runs from 8.0x (worst) through 11.8x (base) to 17.5x (best), all above the common 3x rule of thumb.

Full write-up: [docs/Financial_Model_CaseStudy.docx](docs/Financial_Model_CaseStudy.docx).

## What is in this repository

| Path | Contents |
|---|---|
| [workbooks/Financial_Model_Dashboard.xlsx](workbooks/Financial_Model_Dashboard.xlsx) | The model: formulas on linked tabs, driven by blue input cells |
| [sql/finance-analysis.sql](sql/finance-analysis.sql) | The same P&L, unit economics and variance logic in SQL |
| [data/finance-database.db](data/finance-database.db) | SQLite database with `financial_actuals` and `budget_plan` |
| [powerbi/finance-model.pbix](powerbi/finance-model.pbix) | Power BI report |
| [docs/](docs/) | Case study, a PDF export of the Power BI report, and a Power Pivot upgrade guide |

### Workbook tabs

| Tab | Purpose |
|---|---|
| Financial Model | Monthly P&L and unit economics, formula-driven from blue input cells |
| Budget vs Actual | Variance analysis with over, under and on-track flags |
| Break-Even Analysis | Volume-based break-even table and chart |
| Scenario Analysis | Best, base and worst case drivers |
| Dashboard | KPIs and charts |

The workbook uses native formulas and has no formula errors.

## Run the SQL yourself

Python 3 is enough. This works on an in-memory copy, so the database file is not modified.

```python
import sqlite3

src = sqlite3.connect("data/finance-database.db")
con = sqlite3.connect(":memory:")
src.backup(con)
con.executescript(open("sql/finance-analysis.sql", encoding="utf-8").read())

print(con.execute("SELECT * FROM vw_monthly_pnl LIMIT 3").fetchall())
```

## Proposed extension

[docs/PowerPivot_PowerBI_Upgrade_Guide.docx](docs/PowerPivot_PowerBI_Upgrade_Guide.docx) describes how to rebuild the model as a Power Pivot data model with DAX measures. That rebuild has not been done in this repository.

## Limits

- Synthetic data, so the trends are built into the dataset rather than observed.
- Budget variance conclusions depend on the budget being a straight-line assumption by design.

## Skills shown

Driver-based financial modelling, unit economics (CAC, LTV, payback), variance and break-even analysis, scenario analysis, Excel formulas, SQL replication of a model, Power BI.

*By Srajan Choudhary.*

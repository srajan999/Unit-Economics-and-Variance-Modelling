Financial Performance & Unit Economics Model
By Srajan Choudhary

PURPOSE
A driver-based monthly P&L and unit-economics model for a simulated subscription/D2C business — tracking
CAC, LTV, LTV:CAC ratio, contribution margin, EBITDA, break-even volume, and budget-vs-actual variance.

DATA SOURCE
A synthetic but internally consistent 24-month dataset was generated for this project: a subscription
business starting at 2,000 customers, ARPU ~Rs.499 (slow upsell growth), churn creeping from ~4.5% to
~6% as the base matures, and CAC drifting upward over time (a realistic market-saturation pattern).
Absolute figures are illustrative; the modeling technique is real.

MODEL DESIGN
Built with native Excel formulas across linked tabs (blue input cells drive every calculated metric and
chart). A companion guide, PowerPivot_PowerBI_Upgrade_Guide.docx, documents how to extend this into a
Power Pivot data model with DAX measures in Excel/Power BI Desktop.

TABS
Financial Model     - monthly P&L + unit economics, all formula-driven from blue input cells
Budget vs Actual     - variance analysis with automated over/under/on-track flags
Break-Even Analysis  - volume-based break-even table + chart
Scenario Analysis    - Best/Base/Worst case driver scenarios
Dashboard            - KPIs and charts in one view

# Retail Analytics Dashboard 📊

End-to-end retail sales analysis with **Python (pandas, matplotlib)** and **SQL** — from data generation and cleaning to KPI reporting and dashboard-style charts.

> **Data honesty note:** the dataset is **synthetic** (simulated with a fixed random seed in [`src/generate_data.py`](src/generate_data.py)). It does not represent any real company. Every number below was computed by running the code in this repo, so you can reproduce all of it.

## The problem

A retail business selling across 6 German city regions, 5 product categories and 2 channels (Online / Store) needs to answer:

1. Where does revenue actually come from — which categories, regions and channels?
2. Which categories make money, not just revenue (margin vs. volume)?
3. How much do discounts cost in profit margin?
4. How valuable is the repeat-customer base?

## What I built

| Piece | File | What it does |
|---|---|---|
| Data generator | [`src/generate_data.py`](src/generate_data.py) | Deterministic synthetic dataset: 5,000 orders, 2024–2025, with Q4 seasonality, category-level pricing/margins, discounts and customer segments |
| Analysis | [`src/analysis.py`](src/analysis.py) | Computes KPIs, category/region/channel breakdowns, discount impact; renders 4 charts and writes a computed summary |
| SQL schema | [`sql/schema.sql`](sql/schema.sql) | Table definition + indexes |
| SQL queries | [`sql/analysis_queries.sql`](sql/analysis_queries.sql) | 8 analysis queries: KPIs, MoM growth, revenue share, region × channel matrix, product ranking, discount impact, customer segments, YoY growth — using CTEs and window functions (`LAG`, `RANK`, `SUM() OVER ()`) |
| Outputs | [`outputs/summary.md`](outputs/summary.md), [`outputs/charts/`](outputs/charts/) | Generated KPI summary and charts (committed so results are visible without running code) |

**Stack:** Python · pandas · NumPy · matplotlib · SQL (SQLite dialect, PostgreSQL-adaptable) · Power BI–style KPI reporting

## Key findings (computed from the generated data)

| KPI | Value |
|---|---|
| Orders | 5,000 |
| Unique customers | 2,642 |
| Total revenue | €718,343 |
| Total profit | €236,739 |
| Overall profit margin | 33.0% |
| Average order value | €144 |
| Repeat-customer rate | 55.6% |
| Revenue growth 2025 vs 2024 | +1.9% |

- **Electronics drives revenue, Beauty drives margin.** Electronics is 45.1% of revenue (€324,069) but only a 19.7% profit margin; Beauty is the smallest category by revenue (€63,337) yet earns a 52.3% margin — a classic volume-vs-margin trade-off a category manager would act on.
- **Berlin is the strongest region** (29.8% of revenue), and **Online is the dominant channel** (65.1% of revenue).
- **Deep discounts destroy margin:** full-price orders earn a 37.8% margin, while 30%-discount orders earn just 9.1% — discounting needs a floor, especially in low-margin Electronics.
- **Repeat customers matter:** 55.6% of customers ordered more than once, so retention (not just acquisition) is a lever worth measuring.

## Charts

![Monthly revenue](outputs/charts/monthly_revenue.svg)
![Revenue by category](outputs/charts/revenue_by_category.svg)
![Region and channel](outputs/charts/region_and_channel.svg)
![Top products](outputs/charts/top_products.svg)

## How to run

```bash
pip install -r requirements.txt
python src/generate_data.py   # writes data/retail_sales.csv (deterministic)
python src/analysis.py        # writes outputs/charts/*.png and outputs/summary.md
```

To run the SQL: load `data/retail_sales.csv` into SQLite (or PostgreSQL), apply `sql/schema.sql`, then run the queries in `sql/analysis_queries.sql`.

## What I'd do next with real data

- Replace the synthetic generator with a real POS/e-commerce extract and add data-quality checks (nulls, duplicates, returns).
- Build the same KPIs as an interactive Power BI dashboard with region/category slicers.
- Add cohort retention and RFM scoring per customer for targeted campaigns.

---

**Author:** Lokesh Chamakuri — M.Sc. Data Science student, Berlin · [GitHub](https://github.com/chamakurilokesh866) · [LinkedIn](https://www.linkedin.com/in/lokeshchamakuri/)

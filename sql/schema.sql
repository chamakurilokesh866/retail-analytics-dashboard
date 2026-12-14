-- Retail sales schema (synthetic dataset).
-- Written in standard SQL; runs as-is in SQLite and adapts directly to
-- PostgreSQL (change TEXT dates to DATE if desired).

CREATE TABLE IF NOT EXISTS retail_sales (
    order_id        TEXT PRIMARY KEY,
    order_date      TEXT NOT NULL,          -- ISO date, YYYY-MM-DD
    customer_id     TEXT NOT NULL,
    segment         TEXT NOT NULL,          -- Consumer / Corporate / Home Office
    region          TEXT NOT NULL,          -- German city regions
    channel         TEXT NOT NULL,          -- Online / Store
    category        TEXT NOT NULL,
    product         TEXT NOT NULL,
    quantity        INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_eur  REAL NOT NULL,
    discount_rate   REAL NOT NULL CHECK (discount_rate BETWEEN 0 AND 1),
    unit_cost_eur   REAL NOT NULL,
    revenue_eur     REAL NOT NULL,          -- unit_price * quantity * (1 - discount)
    profit_eur      REAL NOT NULL           -- revenue - unit_cost * quantity
);

CREATE INDEX IF NOT EXISTS idx_retail_order_date ON retail_sales (order_date);
CREATE INDEX IF NOT EXISTS idx_retail_customer   ON retail_sales (customer_id);
CREATE INDEX IF NOT EXISTS idx_retail_category   ON retail_sales (category);
CREATE INDEX IF NOT EXISTS idx_retail_region     ON retail_sales (region);

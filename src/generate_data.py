"""Generate a deterministic SYNTHETIC retail sales dataset.

The data is simulated for portfolio / learning purposes only — it does not
represent any real company, customer, or transaction. A fixed random seed
makes every run produce exactly the same dataset, so the findings in the
README are reproducible.
"""

from pathlib import Path

import numpy as np
import pandas as pd

SEED = 42
N_ORDERS = 5_000
OUT = Path(__file__).resolve().parent.parent / "data" / "retail_sales.csv"

# category -> (products, base price range EUR, typical gross-margin range)
CATALOG = {
    "Electronics": (
        ["Wireless Earbuds", "Smart Watch", "Bluetooth Speaker", "Laptop Stand", "USB-C Hub"],
        (29, 249),
        (0.18, 0.32),
    ),
    "Home & Living": (
        ["Desk Lamp", "Ceramic Mug Set", "Storage Box", "Cotton Bedding", "Air Purifier"],
        (12, 149),
        (0.35, 0.55),
    ),
    "Fashion": (
        ["Running Shoes", "Denim Jacket", "Cotton T-Shirt", "Backpack", "Sunglasses"],
        (15, 129),
        (0.40, 0.60),
    ),
    "Sports": (
        ["Yoga Mat", "Dumbbell Set", "Cycling Helmet", "Water Bottle", "Resistance Bands"],
        (10, 119),
        (0.32, 0.50),
    ),
    "Beauty": (
        ["Face Serum", "Hair Dryer", "Skincare Set", "Electric Toothbrush", "Perfume 50ml"],
        (9, 89),
        (0.45, 0.65),
    ),
}

REGIONS = ["Berlin", "Munich", "Hamburg", "Cologne", "Frankfurt", "Stuttgart"]
REGION_WEIGHTS = [0.30, 0.20, 0.16, 0.13, 0.11, 0.10]
CHANNELS = ["Online", "Store"]
SEGMENTS = ["Consumer", "Corporate", "Home Office"]
SEGMENT_WEIGHTS = [0.62, 0.18, 0.20]


def main() -> None:
    rng = np.random.default_rng(SEED)

    # Order dates across 2024-2025 with a Q4 seasonal uplift.
    start = pd.Timestamp("2024-01-01")
    day_offsets = rng.integers(0, 731, size=N_ORDERS)  # 2024 is a leap year
    dates = start + pd.to_timedelta(day_offsets, unit="D")
    # Resample ~18% of orders into Nov/Dec to simulate holiday seasonality.
    holiday_mask = rng.random(N_ORDERS) < 0.18
    holiday_days = rng.integers(305, 365, size=N_ORDERS)
    dates = pd.DatetimeIndex(
        np.where(
            holiday_mask,
            start + pd.to_timedelta(holiday_days + 365 * rng.integers(0, 2, size=N_ORDERS), unit="D"),
            dates,
        )
    )

    categories = rng.choice(list(CATALOG), size=N_ORDERS, p=[0.28, 0.20, 0.22, 0.15, 0.15])
    products, unit_prices, unit_costs = [], [], []
    for cat in categories:
        names, (lo, hi), (m_lo, m_hi) = CATALOG[cat]
        products.append(names[rng.integers(len(names))])
        price = round(float(rng.uniform(lo, hi)), 2)
        margin = float(rng.uniform(m_lo, m_hi))
        unit_prices.append(price)
        unit_costs.append(round(price * (1 - margin), 2))

    quantity = rng.choice([1, 2, 3, 4, 5], size=N_ORDERS, p=[0.55, 0.25, 0.11, 0.06, 0.03])
    discount = rng.choice([0.0, 0.05, 0.10, 0.15, 0.20, 0.30], size=N_ORDERS,
                           p=[0.45, 0.20, 0.15, 0.10, 0.07, 0.03])
    channel = rng.choice(CHANNELS, size=N_ORDERS, p=[0.64, 0.36])
    region = rng.choice(REGIONS, size=N_ORDERS, p=REGION_WEIGHTS)
    segment = rng.choice(SEGMENTS, size=N_ORDERS, p=SEGMENT_WEIGHTS)
    customer_id = [f"CUST-{i:04d}" for i in rng.integers(1, 3501, size=N_ORDERS)]

    unit_prices = np.array(unit_prices)
    unit_costs = np.array(unit_costs)
    revenue = np.round(unit_prices * quantity * (1 - discount), 2)
    profit = np.round(revenue - unit_costs * quantity, 2)

    df = pd.DataFrame(
        {
            "order_id": [f"ORD-{i:05d}" for i in range(1, N_ORDERS + 1)],
            "order_date": dates.strftime("%Y-%m-%d"),
            "customer_id": customer_id,
            "segment": segment,
            "region": region,
            "channel": channel,
            "category": categories,
            "product": products,
            "quantity": quantity,
            "unit_price_eur": unit_prices,
            "discount_rate": discount,
            "unit_cost_eur": unit_costs,
            "revenue_eur": revenue,
            "profit_eur": profit,
        }
    ).sort_values("order_date").reset_index(drop=True)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(OUT, index=False)
    print(f"Wrote {len(df):,} synthetic orders to {OUT}")
    print(f"Date range: {df['order_date'].min()} to {df['order_date'].max()}")
    print(f"Total revenue: EUR {df['revenue_eur'].sum():,.2f}")


if __name__ == "__main__":
    main()

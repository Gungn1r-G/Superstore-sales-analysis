# Global Superstore — Sales & Profitability Analysis

Data cleaning + SQL + Python analysis on a ~51,000-row global retail sales dataset (2011-2014, 147 countries), identifying where the business is profitable and where it's quietly losing money.

## Key Findings

1. **Discounting above 20% is unprofitable.** Orders with no discount run a 25.3% profit margin. Once discount passes 20%, margin goes negative orders discounted 40%+ lose an average of $90 each.
2. **Tables (Furniture) is the only sub-category losing money overall** down $64K on $757K of sales, driven by a 29% average discount.
3. **Southeast Asia is the weakest region by margin** (2.0%) despite meaningful sales volume, while Canada the smallest market — has the best margin (26.6%).
4. **The business grew every year from 2011-2014** in sales, profit, and order volume.

## Data Quality Issues Found & Fixed

The raw export had real problems, not just formatting:
- A junk column (`ji_lu-shu`) with a constant value across all rows dropped.
- `Order Date` and `Ship Date` were corrupted every row read the literal string `'00:00.0'`. Rather than fabricate dates, I verified the existing `Year` column against the year embedded in `Order ID` (0 mismatches across 51,290 rows) and used `Year` for all time-based analysis instead.
- Column names standardized to snake_case for SQL.

Full logic: [`scripts/clean_data.py`](scripts/clean_data.py)

## Project Structure

```
├── data/
│   ├── raw_superstore.csv       # original export
│   ├── superstore_cleaned.csv   # cleaned, analysis-ready
│   └── superstore.db            # SQLite database (table: orders)
├── scripts/
│   └── clean_data.py            # cleaning pipeline
├── sql/
│   └── analysis_queries.sql     # 8 business-question queries
├── notebooks/
│   └── eda_analysis.ipynb       # full EDA with pandas + matplotlib
├── charts/                      # exported chart images
└── README.md
```

## How to Run

```bash
pip install pandas matplotlib jupyter

# 1. Clean the raw data
python scripts/clean_data.py

# 2. Load into SQLite
python -c "
import pandas as pd, sqlite3
df = pd.read_csv('data/superstore_cleaned.csv')
sqlite3.connect('data/superstore.db').close()
conn = sqlite3.connect('data/superstore.db')
df.to_sql('orders', conn, if_exists='replace', index=False)
"

# 3. Run the SQL queries
sqlite3 data/superstore.db < sql/analysis_queries.sql

# 4. Open the notebook
jupyter notebook notebooks/eda_analysis.ipynb
```

## Charts

![Sales vs Profit by Region](charts/sales_profit_by_region.png)
![Profit Margin by Discount Level](charts/discount_vs_margin.png)
![Profit Margin by Sub-Category](charts/margin_by_subcategory.png)
![Yearly Trend](charts/yearly_trend.png)

## Tools Used

Python (pandas, matplotlib), SQL (SQLite), Jupyter Notebook

## Dataset

Global Superstore a publicly available retail sales dataset (sourced from Kaggle). *https://www.kaggle.com/datasets/abbas829/global-superstore-sales-dataset/code*

## Power BI Dashboard

![Power BI Dashboard](charts/powerbi_dashboard.png)

Interactive dashboard (`superstore_dashboard.pbix`) with region/category/year slicers, built on the cleaned dataset.

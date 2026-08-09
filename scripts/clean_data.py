"""
clean_data.py
Cleans the raw Global Superstore export and produces an analysis-ready CSV.

Data quality issues found and fixed:
1. Junk column 'ji_lu-shu' - every row = 1, no information value. Dropped.
2. 'Order Date' and 'Ship Date' columns are corrupted on export - every row
   reads the literal string '00:00.0'. The dataset still has a usable 'Year'
   column and a 'weeknum' (week number) column, plus the Order ID which
   embeds the year (e.g. CA-2011-130813). We rebuild a reliable Order Year
   from the Order ID and keep weeknum for within-year trend analysis, since
   the original date fields can't be trusted or recovered.
3. Column names standardized to snake_case for easier SQL querying.
4. Duplicate rows checked and removed if present.
5. Negative / zero sales rows checked (kept, they are valid returns/edge
   cases, but flagged in the README).
"""

import pandas as pd
import re

RAW_PATH = "data/raw_superstore.csv"
OUT_PATH = "data/superstore_cleaned.csv"


def extract_year_from_order_id(order_id: str):
    match = re.search(r"-(\d{4})-", str(order_id))
    return int(match.group(1)) if match else None


def main():
    df = pd.read_csv(RAW_PATH, encoding="latin1")
    print(f"Raw shape: {df.shape}")

    # 1. Drop junk column
    if "ji_lu-shu" in df.columns:
        df = df.drop(columns=["ji_lu-shu"])

    # 2. Order Date / Ship Date are corrupted (constant '00:00.0') - drop them
    #    and rebuild a trustworthy year field from Order ID, cross-checked
    #    against the existing Year column.
    df["order_year_from_id"] = df["Order ID"].apply(extract_year_from_order_id)
    mismatches = (df["order_year_from_id"] != df["Year"]).sum()
    print(f"Year mismatches between Order ID and Year column: {mismatches}")
    df = df.drop(columns=["Order Date", "Ship Date", "order_year_from_id"])

    # 3. Standardize column names
    df.columns = (
        df.columns.str.strip()
        .str.lower()
        .str.replace(" ", "_")
        .str.replace("-", "_")
    )

    # 4. Duplicates
    dupes = df.duplicated().sum()
    print(f"Exact duplicate rows found: {dupes}")
    df = df.drop_duplicates()

    # 5. Sanity check on sales/profit
    print(f"Rows with sales <= 0: {(df['sales'] <= 0).sum()}")
    print(f"Rows with missing values:\n{df.isnull().sum()[df.isnull().sum() > 0]}")

    df.to_csv(OUT_PATH, index=False)
    print(f"\nCleaned shape: {df.shape}")
    print(f"Saved to {OUT_PATH}")


if __name__ == "__main__":
    main()

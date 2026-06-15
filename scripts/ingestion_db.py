"""
ingestion_db.py
---------------
Customer Behaviour Analysis — Data Cleaning & PostgreSQL Ingestion Script

This script:
  1. Loads the raw customer shopping behaviour CSV
  2. Cleans and transforms the data (same steps as the EDA notebook)
  3. Connects to a PostgreSQL database
  4. Ingests the cleaned data into the 'customer_behaviour_analysis' table

Usage:
    python ingestion_db.py

Author: Rohit Raja
"""

import pandas as pd
import numpy as np
import urllib.parse
from sqlalchemy import create_engine, text


# ─────────────────────────────────────────────
# CONFIGURATION — update these before running
# ─────────────────────────────────────────────
DB_CONFIG = {
    "username": "postgres",
    "password": "Rohit123",       # will be URL-encoded automatically
    "host":     "localhost",
    "port":     "5432",
    "database": "Customer_Behaviour",
}

CSV_PATH   = "customer_shopping_behavior.csv"
TABLE_NAME = "customer_behaviour_analysis"


# ─────────────────────────────────────────────
# STEP 1 — Load raw data
# ─────────────────────────────────────────────
def load_data(path: str) -> pd.DataFrame:
    print(f"📂 Loading dataset from: {path}")
    df = pd.read_csv(path)
    print(f"   Shape after load : {df.shape}")
    return df


# ─────────────────────────────────────────────
# STEP 2 — Fix Category column
# ─────────────────────────────────────────────
def fix_category(df: pd.DataFrame) -> pd.DataFrame:
    print("🔧 Fixing 'Category' column based on 'Item Purchased' mapping...")

    correct_mapping = {
        # Clothing
        "T-shirt": "Clothing", "Shirt": "Clothing", "Shorts": "Clothing",
        "Hoodie": "Clothing", "Pants": "Clothing", "Socks": "Clothing",
        "Jeans": "Clothing", "Blouse": "Clothing", "Skirt": "Clothing",
        "Sweater": "Clothing", "Dress": "Clothing",

        # Accessories
        "Sunglasses": "Accessories", "Gloves": "Accessories",
        "Jewelry": "Accessories", "Hat": "Accessories",
        "Handbag": "Accessories", "Backpack": "Accessories",
        "Belt": "Accessories", "Scarf": "Accessories",
        "Bag": "Accessories",

        # Electronics
        "Laptop": "Electronics", "Phone": "Electronics",
        "Headphones": "Electronics", "Watch": "Electronics",

        # Footwear
        "Shoes": "Footwear", "Sandals": "Footwear",
        "Sneakers": "Footwear", "Boots": "Footwear",

        # Outerwear
        "Coat": "Outerwear", "Jacket": "Outerwear",
    }

    df["Category"] = df["Item Purchased"].map(correct_mapping)
    unmapped = df["Category"].isnull().sum()
    if unmapped:
        print(f"   ⚠️  {unmapped} rows could not be mapped — check 'Item Purchased' values")
    else:
        print("   ✔ All items mapped successfully")
    return df


# ─────────────────────────────────────────────
# STEP 3 — Treat null values in 'Size'
# ─────────────────────────────────────────────
def fix_size(df: pd.DataFrame) -> pd.DataFrame:
    print("🔧 Treating null values in 'Size' column...")

    df.loc[df["Category"] == "Electronics", "Size"] = "Not Applicable"
    df.loc[df["Category"] == "Accessories", "Size"] = "Free Size"
    df.loc[df["Category"] == "Footwear",    "Size"] = "Not Available"

    # For Clothing — fill nulls with mode
    clothing_mode = df[df["Category"] == "Clothing"]["Size"].mode()
    if not clothing_mode.empty:
        df.loc[
            (df["Category"] == "Clothing") & (df["Size"].isnull()), "Size"
        ] = clothing_mode[0]

    remaining_nulls = df["Size"].isnull().sum()
    print(f"   Remaining nulls in 'Size': {remaining_nulls}")
    return df


# ─────────────────────────────────────────────
# STEP 4 — Fill null values in other columns
# ─────────────────────────────────────────────
def fill_nulls(df: pd.DataFrame) -> pd.DataFrame:
    print("🔧 Filling null values...")

    # Review Rating — fill with per-item mean
    df["Review Rating"] = df["Review Rating"].fillna(
        df.groupby("Item Purchased")["Review Rating"].transform("mean")
    )
    df["Review Rating"] = df["Review Rating"].round(2)
    print("   ✔ 'Review Rating' nulls filled with per-item mean")

    # Previous Purchases — fill with 0
    df["Previous Purchases"] = df["Previous Purchases"].fillna(0)
    print("   ✔ 'Previous Purchases' nulls filled with 0")

    # Purchase Amount (USD) — fill with per-item mean
    df["Purchase Amount (USD)"] = df["Purchase Amount (USD)"].fillna(
        df.groupby("Item Purchased")["Purchase Amount (USD)"].transform("mean")
    )
    print("   ✔ 'Purchase Amount (USD)' nulls filled with per-item mean")

    remaining = df.isnull().sum().sum()
    print(f"   Total remaining nulls across dataset: {remaining}")
    return df


# ─────────────────────────────────────────────
# STEP 5 — Remove duplicates
# ─────────────────────────────────────────────
def remove_duplicates(df: pd.DataFrame) -> pd.DataFrame:
    before = len(df)
    df = df.drop_duplicates(subset=["Customer ID"], keep="first")
    after = len(df)
    print(f"🗑️  Duplicates removed: {before - after} rows | Remaining: {after} rows")
    return df


# ─────────────────────────────────────────────
# STEP 6 — Standardize column names
# ─────────────────────────────────────────────
def standardize_columns(df: pd.DataFrame) -> pd.DataFrame:
    print("🔧 Standardizing column names for SQL compatibility...")
    df.columns = df.columns.str.replace(" ", "_").str.lower()
    df = df.rename(columns={"purchase_amount_(usd)": "purchase_amount"})
    print(f"   Columns: {list(df.columns)}")
    return df


# ─────────────────────────────────────────────
# STEP 7 — Connect to PostgreSQL
# ─────────────────────────────────────────────
def get_engine(config: dict):
    print("🔌 Connecting to PostgreSQL database...")
    encoded_password = urllib.parse.quote_plus(config["password"])
    url = (
        f"postgresql+psycopg2://{config['username']}:{encoded_password}"
        f"@{config['host']}:{config['port']}/{config['database']}"
    )
    engine = create_engine(url)
    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        print("   ✔ PostgreSQL Connected Successfully!")
    except Exception as e:
        print(f"   ❌ Connection failed: {e}")
        raise
    return engine


# ─────────────────────────────────────────────
# STEP 8 — Load cleaned data into PostgreSQL
# ─────────────────────────────────────────────
def ingest(df: pd.DataFrame, engine, table: str) -> None:
    print(f"📤 Ingesting data into table '{table}'...")
    df.to_sql(table, con=engine, if_exists="replace", index=False)

    row_count = pd.read_sql(f"SELECT COUNT(*) AS count FROM {table}", engine)
    print(f"   ✔ Data successfully loaded!")
    print(f"   Rows in '{table}': {row_count['count'].iloc[0]}")


# ─────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────
def main():
    print("\n" + "=" * 55)
    print("  Customer Behaviour Analysis — Data Ingestion Pipeline")
    print("=" * 55 + "\n")

    df = load_data(CSV_PATH)
    df = fix_category(df)
    df = fix_size(df)
    df = fill_nulls(df)
    df = remove_duplicates(df)
    df = standardize_columns(df)

    print(f"\n✅ Final cleaned dataset shape: {df.shape}")
    print(df.head(3).to_string())

    engine = get_engine(DB_CONFIG)
    ingest(df, engine, TABLE_NAME)

    print("\n" + "=" * 55)
    print("  Pipeline Completed Successfully!")
    print("=" * 55 + "\n")


if __name__ == "__main__":
    main()

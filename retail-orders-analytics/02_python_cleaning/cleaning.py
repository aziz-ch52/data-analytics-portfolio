import os
import pandas as pd
import numpy as np


def clean_retail_orders(input_path: str, output_path: str) -> pd.DataFrame:
    """
    End-to-end data cleaning pipeline for retail_orders_raw.csv.
    Standardizes column names, fixes whitespace/text casing, handles invalid dates
    and numeric outliers, recalculates revenue metrics, and exports clean CSV.
    """
    if not os.path.exists(input_path):
        raise FileNotFoundError(f"Raw dataset not found at: {input_path}")

    df = pd.read_csv(input_path)
    initial_rows = len(df)
    print(f"Loaded raw dataset: {initial_rows:,} rows, {df.shape[1]} columns")

    # 1. Standardize column names (snake_case)
    df.columns = (
        df.columns.str.strip()
        .str.lower()
        .str.replace(r"[^a-z0-9]+", "_", regex=True)
        .str.strip("_")
    )

    # 2. Remove exact duplicate orders
    df = df.drop_duplicates(subset=["order_id"], keep="first").copy()
    print(f"Removed {initial_rows - len(df)} duplicate rows")

    # 3. Strip leading/trailing whitespace across all string columns
    # (Fixes trailing spaces like 'Delivered ', 'UPI ', 'Home & Kitchen ')
    str_cols = df.select_dtypes(include=["object"]).columns
    for col in str_cols:
        df[col] = df[col].astype(str).str.strip()
        df[col] = df[col].replace({"nan": np.nan, "None": np.nan, "Null": np.nan, "": np.nan})

    # 4. Standardize categorical text formatting
    title_cols = [
        "customer_name", "city", "state", "product_name",
        "category", "sub_category", "payment_method", "order_status"
    ]
    for col in title_cols:
        if col in df.columns:
            df[col] = df[col].str.title()

    # Keep 'UPI' uppercase after title-casing
    if "payment_method" in df.columns:
        df["payment_method"] = df["payment_method"].replace({"Upi": "UPI"}).fillna("Unknown")

    if "gender" in df.columns:
        df["gender"] = df["gender"].str.title().fillna("Unrecognized")

    for col in ["sub_category", "state"]:
        if col in df.columns:
            df[col] = df[col].fillna("Unknown")

    # 5. Clean email and phone formats
    if "email" in df.columns:
        df["email"] = df["email"].str.lower()

    if "phone" in df.columns:
        df["phone"] = df["phone"].astype(str).str.replace(r"\D", "", regex=True)

    # 6. Parse dates & handle invalid ship_date entries (e.g., '00:00:00')
    df["order_date"] = pd.to_datetime(df["order_date"], errors="coerce")
    df["ship_date"] = pd.to_datetime(df["ship_date"], errors="coerce")

    # 7. Clean numeric columns (age, quantity, unit_price, discount, rating)
    df["age"] = pd.to_numeric(df["age"], errors="coerce")
    df.loc[(df["age"] < 15) | (df["age"] > 100), "age"] = np.nan

    df["unit_price"] = pd.to_numeric(df["unit_price"], errors="coerce").fillna(0)
    df["quantity"] = pd.to_numeric(df["quantity"], errors="coerce").fillna(1)
    df["discount"] = pd.to_numeric(df["discount"], errors="coerce").fillna(0.0).clip(0, 1)
    df["rating"] = pd.to_numeric(df["rating"], errors="coerce").fillna(0).astype(int)

    # 8. Feature engineering & metric recalculation
    df["delivery_days"] = (df["ship_date"] - df["order_date"]).dt.days
    df["delivery_days"] = df["delivery_days"].fillna(0).clip(lower=0).astype(int)

    df["gross_revenue"] = (df["unit_price"] * df["quantity"]).round(2)
    df["net_revenue"] = (df["gross_revenue"] * (1 - df["discount"])).round(2)
    df["order_month"] = df["order_date"].dt.to_period("M").astype(str)

    # 9. Export cleaned dataset
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    df.to_csv(output_path, index=False)
    print(f"Successfully exported cleaned dataset to: {output_path}")
    print(f"Final shape: {df.shape[0]:,} rows, {df.shape[1]} columns")

    return df


if __name__ == "__main__":
    # Resolve paths relative to 02_python_cleaning/
    BASE_DIR = os.path.dirname(os.path.abspath(__file__))
    RAW_DATA_PATH = os.path.join(BASE_DIR, "..", "data", "raw", "retail_orders_raw.csv")
    CLEANED_DATA_PATH = os.path.join(BASE_DIR, "..", "data", "cleaned", "retail_orders_cleaned.csv")

    clean_retail_orders(RAW_DATA_PATH, CLEANED_DATA_PATH)
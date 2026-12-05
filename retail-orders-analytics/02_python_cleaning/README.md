# Python Data Cleaning Pipeline (`02_python_cleaning`)

This directory contains the automated ETL script and interactive auditing notebook used to transform raw retail order logs (`data/raw/retail_orders_raw.csv`) into an analysis-ready dataset (`data/cleaned/retail_orders_cleaned.csv`).

## Files in This Folder

| File                 | Purpose                                                                                                                                                     |
|:---------------------|:------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **`cleaning.py`**    | Production Python script containing the modular `clean_retail_orders()` function. Runs end-to-end via CLI to standardize, clean, and export the final CSV.  |
| **`cleaning.ipynb`** | Interactive Jupyter Notebook used for pre-cleaning data profiling, anomaly detection, executing `cleaning.py`, and running post-cleaning validation checks. |

## What Was Cleaned & Standardized

1. **Schema & Deduplication**
   * Converted all column headers to standardized `snake_case` (`gross_revenue`, `net_revenue`, `order_status`).
   * Removed duplicate records based on `order_id`.

2. **Text & Categorical Consolidation**
   * Stripped leading/trailing whitespace that previously split identical categories (e.g., `'Delivered '`, `'UPI '`, `'Home & Kitchen '`).
   * Standardized title casing across categorical columns while preserving uppercase formatting for `UPI` and lowercase for `email`.
   * Replaced string `'Null'` and missing values with standardized labels (`Unknown` for states/sub-categories, `Unrecognized` for gender).
  
3. **Date & Numeric Hygiene**
   * Parsed `order_date` and `ship_date` into valid datetime objects, coercing malformed `00:00:00` timestamps into `NaT`.
   * Replaced invalid `age` entries (`0` or `'Null'`) and out-of-range values (`< 15` or `> 100`) with `NaN`.
   * Cleaned phone numbers to digits-only and imputed missing `quantity` values to `1`.

4. **Feature Engineering & Metric Recalculation**
   * Calculated `delivery_days` from `ship_date - order_date` (clamped at `>= 0`).
   * Recalculated `gross_revenue` (`unit_price * quantity`) and `net_revenue` (`gross_revenue * (1 - discount)`).
   * Extracted `order_month` (`YYYY-MM`) for time-series reporting in SQL and Power BI.

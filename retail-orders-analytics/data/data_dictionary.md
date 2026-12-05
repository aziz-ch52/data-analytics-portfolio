# Retail Orders — Data Dictionary & Transformation Log

Documentation of the schema, column definitions, and end-to-end data transformations applied to convert `data/raw/retail_orders_raw.csv` into `data/cleaned/retail_orders_cleaned.csv`.

---

## 1. Dataset Overview & Pipeline Summary

| Metric | Raw Dataset (`retail_orders_raw.csv`) | Cleaned Dataset (`retail_orders_cleaned.csv`) |
| :--- | :--- | :--- |
| **Row Count** | `8,195` rows | `8,025` rows (`170` duplicate `order_id` records removed) |
| **Column Count** | `22` raw columns | `25` columns (`3` engineered financial & time-series columns added) |
| **Primary Key** | `order_id` (contained duplicates) | `order_id` (100% unique) |
| **Currency** | Mixed / unformatted strings | Indian Rupee (`₹`, standardized numeric `DECIMAL`/`FLOAT`) |

---

## 2. Raw-to-Cleaned Transformation Pipeline

The following transformations were executed via `02_python_cleaning/cleaning.py`:

1. **Deduplication & Column Standardization:**
   * Standardized all column names to `snake_case`.
   * Removed **170 duplicate order records** based on `order_id`, keeping the first valid entry (`8,195` → `8,025` rows).
2. **Text & Categorical Hygiene:**
   * Stripped leading/trailing whitespace that split identical categories (e.g., `'Delivered '`, `'UPI '`, `'Home & Kitchen '`).
   * Applied consistent Title Case across names, cities, states, categories, and order statuses while preserving uppercase `UPI` and lowercase `email`.
   * Standardized missing/null strings (`'Null'`, `'None'`, `''`) into `NaN` for dates/numbers and `'Unknown'` / `'Unrecognized'` for categorical fields.
3. **Date & Numeric Parsing:**
   * Parsed `order_date` and `ship_date` into ISO date format (`YYYY-MM-DD`), converting malformed `00:00:00` timestamps into `NaT`.
   * Cleaned `age` by converting string `'Null'` and invalid ages (`0`, `< 15`, or `> 100`) to `NaN` (`527` missing/invalid values handled).
   * Stripped non-digit characters from `phone`, coerced `unit_price` and `discount` to numeric types (clamping `discount` between `0.0` and `1.0`), and imputed missing `quantity` values to `1`.
4. **Feature Engineering (3 New Columns):**
   * Recalculated `delivery_days` as `(ship_date - order_date)` in days (clamped at `>= 0`, defaulting unshipped orders to `0`).
   * Derived `gross_revenue` (`unit_price * quantity`), `net_revenue` (`gross_revenue * (1 - discount)`), and `order_month` (`YYYY-MM`).

---

## 3. Cleaned Schema & Column Dictionary (`25` Columns)

| # | Column Name | Data Type | Source | Description & Transformation Rule |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `order_id` | `VARCHAR` | Raw | Unique order identifier (e.g., `ORD-204930`). Deduplicated primary key. |
| 2 | `order_date` | `DATE` | Raw | Date the order was placed (`YYYY-MM-DD`). Invalid formats coerced to null. |
| 3 | `ship_date` | `DATE` | Raw | Date the order shipped (`YYYY-MM-DD`). Null (`NaN`) for unshipped/cancelled orders. |
| 4 | `customer_id` | `VARCHAR` | Raw | Unique customer identifier (e.g., `C10825`). |
| 5 | `customer_name` | `VARCHAR` | Raw | Full name of the customer, whitespace-trimmed and Title-Cased. |
| 6 | `email` | `VARCHAR` | Raw | Customer email address, standardized to lowercase. |
| 7 | `phone` | `VARCHAR` / `FLOAT` | Raw | Customer contact number stripped of spaces, dashes, and non-digit symbols. |
| 8 | `age` | `INT` / `FLOAT` | Raw | Customer age in years (valid range `15–100`; `0` and `'Null'` converted to `NaN`). |
| 9 | `gender` | `VARCHAR` | Raw | Customer gender (`Male`, `Female`, or `Unrecognized`). |
| 10 | `city` | `VARCHAR` | Raw | Customer delivery city, trimmed and Title-Cased (e.g., `Surat`, `Ahmedabad`). |
| 11 | `state` | `VARCHAR` | Raw | Customer delivery state (`Gujarat`, `Maharashtra`, etc.; nulls mapped to `Unknown`). |
| 12 | `product_id` | `VARCHAR` | Raw | Unique SKU identifier (e.g., `P1021`). |
| 13 | `product_name` | `VARCHAR` | Raw | Standardized product title, trimmed and Title-Cased. |
| 14 | `category` | `VARCHAR` | Raw | Top-level product category (`Electronics`, `Fashion`, `Home & Kitchen`, etc.). |
| 15 | `sub_category` | `VARCHAR` | Raw | Product sub-category (`Smartphones`, `Laptops`, `Skincare`, etc.; nulls mapped to `Unknown`). |
| 16 | `unit_price` | `DECIMAL(10,2)` | Raw | Price per single unit in INR (`₹`). |
| 17 | `quantity` | `INT` | Raw | Number of units purchased per order (missing values imputed to `1`). |
| 18 | `discount` | `DECIMAL(4,2)` | Raw | Promotional discount rate applied (`0.00` to `1.00`, e.g., `0.10` = 10%). |
| 19 | `payment_method` | `VARCHAR` | Raw | Payment mode (`UPI`, `Cash On Delivery`, `Credit Card`, `Debit Card`, `Net Banking`, `Wallet`, `Unknown`). |
| 20 | `order_status` | `VARCHAR` | Raw | Fulfillment state (`Delivered`, `Cancelled`, `Returned`, `Shipped`, `Processing`). |
| 21 | `rating` | `INT` | Raw | Customer product/delivery rating (`1` to `5`; `0` indicates unrated/unfulfilled order). |
| 22 | `delivery_days` | `INT` | Raw / Recalculated | Days elapsed between `order_date` and `ship_date` (`>= 0`). |
| 23 | `gross_revenue` | `DECIMAL(12,2)` | **Engineered** | Pre-discount line total in INR: `unit_price * quantity`. |
| 24 | `net_revenue` | `DECIMAL(12,2)` | **Engineered** | Realized post-discount revenue in INR: `gross_revenue * (1 - discount)`. |
| 25 | `order_month` | `VARCHAR(7)` | **Engineered** | Year-Month period (`YYYY-MM`) extracted from `order_date` for trend analysis. |

# Retail Orders — Data Cleaning & Quality Assurance

> Transforming raw retail transaction data into a consistent, validated, and analysis-ready dataset using Microsoft Excel and Power Query.

---

## 📌 Project Overview

This phase of the **Retail Orders End-to-End Analytics Pipeline** focuses on identifying, correcting, standardizing, and validating data quality issues within a raw retail orders dataset.

Before performing business analysis, KPI calculations, dashboard development, SQL analysis, or Python-based data processing, the dataset was subjected to a structured data cleaning and quality assurance workflow.

The objective was to transform inconsistent raw transactional data into a reliable dataset while preserving the original source file and documenting every major cleaning decision.

### Project Objectives

- Identify and resolve duplicate transaction records.
- Standardize inconsistent data types and formatting.
- Correct invalid, missing, and anomalous values.
- Normalize currency, numerical, percentage, date, and categorical fields.
- Improve consistency across customer, product, geographic, and transactional attributes.
- Validate the cleaned dataset using reconciliation and quality checks.
- Prepare a standardized dataset for downstream analytics workflows.

---

## 📂 Project Information

| Attribute | Details |
|---|---|
| Project | Retail Orders End-to-End Analytics Pipeline |
| Phase | `01_excel_cleaning` |
| Primary Tools | Microsoft Excel, Power Query |
| Input Dataset | `retail_orders_raw.csv` |
| Input Records | 8,195 |
| Input Columns | 22 |
| Final Records | 8,000 unique orders |
| Records Removed | 195 duplicate order IDs |
| Cleaning Environment | Microsoft Excel & Power Query |
| Export Format | CSV UTF-8 |
| Final Dataset | `retail_orders_clean.csv` |
| Status | Completed |

---

## 🛠️ Tools & Techniques

### Tools

- **Microsoft Excel** — Data inspection, formula-based transformations, validation, reconciliation, and Pivot Table analysis.
- **Power Query** — Data type conversion, cleaning, normalization, transformation, and repeatable data preparation workflows.

### Techniques Applied

- Duplicate detection and removal
- Text trimming and character cleaning
- Data type conversion
- Date parsing and normalization
- Missing value treatment
- Sentinel value detection
- Outlier and anomaly investigation
- Currency standardization
- Percentage normalization
- Categorical standardization
- Lookup-based data enrichment
- Calculated column creation
- Data validation and reconciliation
- Pivot Table analysis

---

## 📊 Dataset Overview

The raw dataset contains **8,195 records and 22 columns** representing retail orders, customers, products, payment information, geographical attributes, and fulfillment details.

The dataset contained several data quality issues that could compromise analytical results if left untreated.

### Major Data Quality Issues

| Data Quality Issue | Examples | Potential Impact |
|---|---|---|
| Duplicate records | Repeated `order_id` values | Inflated order counts and revenue |
| Mixed data types | Numbers and dates stored as text | Incorrect calculations and sorting |
| Inconsistent date formats | `Aug 14, 2025`, `DD/MM/YYYY`, `YYYY-MM-DD` | Invalid chronological analysis |
| Currency inconsistencies | `₹926`, `Rs. 872`, `45,580` | Incorrect numerical calculations |
| Invalid numerical values | `-1`, `0`, `99`, `150` | Distorted analytical results |
| Mixed percentage scales | `0.10` and `10` | Incorrect discount calculations |
| Missing values | Blank fields and `"NULL"` strings | Incomplete analysis |
| Inconsistent categories | `"Home And Kitchen"` vs `"Home & Kitchen"` | Fragmented reporting |
| Invalid dates | Shipping date earlier than order date | Incorrect delivery duration |
| Inconsistent status labels | `"Canceled"`, `"Returneded"` | Incorrect order status reporting |
| Geographic inconsistencies | `"Bombay"`, `"Bangalore"`, `"MH"` | Incorrect regional grouping |
| Incorrect product prices | 10x price entry errors | Distorted revenue and profitability |

---

## 🧹 Data Cleaning Workflow

The cleaning process was divided into multiple stages to ensure data integrity, consistency, and traceability.

### 1. Duplicate Removal & Structural Integrity

#### Issues Identified

- Duplicate `order_id` records.
- Leading and trailing spaces.
- Non-printable and unwanted characters in text fields.

#### Actions Performed

- Identified duplicate order IDs.
- Removed duplicate records using `order_id` as the deduplication key.
- Reduced the dataset from 8,195 records to 8,000 unique orders.
- Applied `TRIM()` and `CLEAN()` transformations to relevant text columns.

#### Columns Affected

- `order_id`
- `customer_name`
- `category`
- `city`
- `order_status`
- `payment_method`

#### Business Impact

Prevents duplicate transactions from artificially inflating order volume, revenue, and other order-level metrics while improving consistency in grouping and filtering.

---

### 2. Date & Timeline Standardization

#### Issues Identified

- Multiple date formats stored as text.
- Invalid shipping dates.
- Placeholder dates.
- Missing or inconsistent `delivery_days` values.
- Shipping dates occurring before order dates.

#### Actions Performed

- Parsed date values into a consistent Date data type.
- Standardized date display using ISO-style formatting: `YYYY-MM-DD`.
- Identified 55 records containing shipping date anomalies.
- Investigated recurring placeholder date `2024-12-31`.
- Nullified invalid placeholder shipping dates instead of deleting otherwise valid orders.
- Cleared `delivery_days` for orders in `Cancelled`, `Processing`, and `Shipped` statuses.
- Preserved missing delivery duration values for `Delivered` and `Returned` records where reliable source information was unavailable.

#### Columns Affected

- `order_date`
- `ship_date`
- `delivery_days`

#### Business Impact

Improves chronological accuracy, prevents negative shipping durations, and protects delivery performance analysis from misleading values and invalid imputations.

---

### 3. Numeric, Currency & Pricing Standardization

#### Issues Identified

- Prices stored as text.
- Inconsistent currency representations.
- Commas embedded in numerical values.
- Invalid quantity values.
- Mixed discount scales.
- Incorrect product price entries.

#### Actions Performed

**Unit Price**

- Removed currency symbols such as `₹`.
- Removed text prefixes such as `Rs.`.
- Removed thousand separators where they were used as formatting characters.
- Converted price values into numeric data types.
- Standardized currency display to INR.
- Investigated suspected 10x pricing errors.
- Cross-checked affected prices against the product master reference table.

**Quantity**

- Converted textual quantity `"two"` to `2`.
- Identified invalid sentinel values `-1`, `0`, and `99`.
- Replaced invalid quantity codes with null values.
- Converted quantity into a Whole Number data type.

**Discount**

- Normalized decimal and whole-number discount representations.
- Converted percentage values such as `10`, `15`, and `20` into decimal representations such as `0.10`, `0.15`, and `0.20`.
- Standardized discount values to a 0–1 scale.
- Replaced `"NULL"` strings and blank discounts with `0`.

#### Columns Affected

- `unit_price`
- `quantity`
- `discount`

#### Business Impact

Ensures accurate revenue calculations, consistent discount analysis, and reliable numerical aggregation without text conversion errors or pricing anomalies.

---

### 4. Customer & Contact Data Standardization

#### Issues Identified

- Inconsistent phone number formatting.
- Invalid age values.
- Inconsistent gender labels.
- City name variations.
- State abbreviations and missing geographical values.

#### Actions Performed

**Phone Numbers**

- Converted phone number fields into Text data types.
- Removed inconsistent symbols, spaces, and leading formatting characters.
- Extracted the final 10 digits for standardization.

**Age**

- Identified invalid values such as `-1`, `0`, and `150`.
- Replaced values outside the defined acceptable age range of 15–90 with null.

**Gender**

- Standardized gender labels into:
  - `Male`
  - `Female`
- Converted missing values into null.

**City & State**

Standardized geographical names using canonical city naming conventions.

| Original Value | Standardized Value |
|---|---|
| Amdavad | Ahmedabad |
| Bombay | Mumbai |
| Madras | Chennai |
| Calcutta | Kolkata |
| Bangalore | Bengaluru |
| Bangaluru | Bengaluru |
| Baroda | Vadodara |
| New New Delhi | Delhi |
| MH | Maharashtra |
| GJ | Gujarat |

- Standardized city and state names.
- Replaced missing or invalid state values using deterministic city-to-state lookup logic.
- Used a geographic mapping table for consistent state assignment.

#### Columns Affected

- `phone`
- `age`
- `gender`
- `city`
- `state`

#### Business Impact

Improves customer segmentation, demographic analysis, geographic reporting, and consistency across customer-related dimensions.

---

### 5. Product & Transaction Standardization

#### Issues Identified

- Inconsistent category naming.
- Missing sub-category values.
- Payment method abbreviations.
- Blank payment method values.
- Inconsistent order status spelling and formatting.

#### Actions Performed

**Category Standardization**

Normalized category names, punctuation, spacing, and capitalization.

| Original Value | Standardized Value |
|---|---|
| Home And Kitchen | Home & Kitchen |
| Books And Stationery | Books & Stationery |
| Beauty And Health | Beauty & Health |

**Sub-Category**

- Identified missing sub-category values.
- Recovered 329 missing sub-category values using product-level reference mappings.
- Used `product_id` as the lookup key against the product master.

**Payment Method**

| Original Value | Standardized Value |
|---|---|
| `Dc` | Debit Card |
| `Cc` | Credit Card |
| `UPI`, `Upi` | UPI |
| Blank | Not Provided |

- Standardized payment method labels and capitalization.
- Replaced 309 blank payment method values with `Not Provided`.

**Order Status**

Standardized inconsistent status values into five canonical categories.

| Original Value | Standardized Value |
|---|---|
| Canceled | Cancelled |
| Returnededed | Returned |
| Returneded | Returned |
| Delivered | Delivered |
| Shipped | Shipped |
| Processing | Processing |

- Removed trailing spaces.
- Corrected inconsistent spellings.
- Standardized order status values.

#### Columns Affected

- `category`
- `sub_category`
- `payment_method`
- `order_status`

#### Business Impact

Eliminates duplicate categorical groups, improves reporting consistency, and enables reliable category, payment, and order fulfillment analysis.

---

## ⚙️ Feature Engineering

Three calculated columns were introduced to support downstream analytical workflows.

| Column | Formula | Purpose |
|---|---|---|
| `gross_revenue` | `unit_price × quantity` | Revenue before discount |
| `net_revenue` | `gross_revenue × (1 - discount)` | Revenue after discount |
| `order_month` | `YYYY-MM` derived from `order_date` | Monthly trend analysis |

### Formula Logic

#### Gross Revenue

```excel
=N([@[unit_price]])*N([@[quantity]])
```

Calculates the total transaction value before discount.

#### Net Revenue

```excel
=[@[gross_revenue]]*(1-N([@[discount]]))
```

Calculates the transaction value after applying the discount.

#### Order Month

```excel
=TEXT([@[order_date]],"yyyy-mm")
```

Extracts the year-month period to simplify monthly aggregation and trend analysis.

---

## 📁 Workbook Architecture

The Excel workbook was structured to separate cleaned transactional data, reference tables, analytical outputs, and quality assurance checks.

### `retail_orders_cleaning.xlsx`

| Worksheet | Description |
|---|---|
| `cleaned_data` | Master cleaned dataset containing 8,000 unique order records |
| `lookup_tables` | Product master, geographic mapping, and standardization reference tables |
| `pivot_analysis` | Pivot Table analysis covering key retail performance metrics |
| `audit_qa` | Data quality checks, reconciliations, and validation formulas |

### Lookup Tables

Reference tables were used to support deterministic transformations and consistent standardization.

| Reference Table | Purpose |
|---|---|
| `tbl_products` | Product-level lookup for price validation and sub-category recovery |
| `tbl_geo` | City-to-state mapping for geographic standardization |
| Standardization references | Canonical values for categories, payment methods, and order statuses |

---

## 📈 Pivot Table Analysis

The cleaned dataset was prepared for executive-level exploratory analysis through Pivot Tables.

### Analysis Areas

| Analysis | Business Question |
|---|---|
| Category Revenue | Which product categories contribute the most revenue? |
| Monthly Revenue Trends | How does revenue change over time? |
| Order Status Distribution | What is the distribution of delivered, returned, cancelled, shipped, and processing orders? |
| Return Rate Analysis | What proportion of orders are returned? |
| Regional Delivery Performance | How do delivery timelines vary across regions? |
| Payment Method Adoption | Which payment methods are most frequently used? |

These analyses establish an initial understanding of retail performance and support the next stages of dashboarding and advanced analytics.

---

## 🔍 Data Quality Assurance & Validation

A dedicated QA layer was incorporated to validate the cleaned dataset before export.

### Validation Checks

| Validation | Expected Result |
|---|---|
| Duplicate `order_id` values | 0 |
| Total unique order records | 8,000 |
| Invalid order status values | 0 |
| Invalid date/status combinations | 0 |
| Formula errors such as `#VALUE!` | 0 |
| Incorrect data types | None in validated columns |
| Unstandardized categorical labels | None in validated categories |

### Reconciliation

The cleaned dataset was reconciled against the original dataset to confirm that:

- Duplicate records were handled consistently.
- Valid orders were preserved.
- Invalid values were corrected, standardized, or converted to null.
- Revenue calculations were based on standardized numerical data.
- The final dataset was suitable for downstream analytical workflows.

---

## 📤 Data Export & Downstream Compatibility

The final cleaned dataset was exported as a **CSV UTF-8** file.

### Export Specifications

| Attribute | Specification |
|---|---|
| Format | CSV |
| Encoding | UTF-8 |
| Records | 8,000 |
| Duplicate Order IDs | 0 |
| Currency Symbols | Removed from underlying numeric values |
| Numeric Columns | Numeric values without display formatting |
| Null Values | Preserved appropriately |
| Date Columns | Standardized date values |
| Compatibility | Excel, Python, Pandas, SQL |

The export was designed to preserve actual underlying values rather than Excel display formatting.

For example:

| Excel Display | CSV Value |
|---|---|
| ₹17,999.00 | `17999` |
| 10% | `0.10` |
| 2 Units | `2` |

This ensures downstream tools can interpret the values correctly without unnecessary string parsing.

---

## 📌 Key Outcomes

| Metric | Result |
|---|---:|
| Initial Records | 8,195 |
| Duplicate Records Removed | 195 |
| Final Unique Records | 8,000 |
| Duplicate Order IDs | 0 |
| Original Columns | 22 |
| Data Quality Issues Addressed | Multiple |
| Missing Sub-Categories Recovered | 329 |
| Invalid Shipping Date Records Investigated | 55 |
| Excel & Power Query Cleaning | Completed |
| Data Quality QA | Implemented |

### Improvements Achieved

- Eliminated duplicate order records.
- Standardized numerical and date data types.
- Improved customer, product, and geographical consistency.
- Resolved mixed currency and percentage representations.
- Corrected identified product price anomalies.
- Improved completeness of product hierarchy data.
- Established data validation and reconciliation checks.
- Created a reusable, analysis-ready dataset for downstream processing.

---

## ⚠️ Data Cleaning Principles

The following principles guided the cleaning process:

1. **Preserve the original source** — Raw data was not overwritten.
2. **Prioritize data integrity** — Invalid data was not blindly replaced with assumed values.
3. **Use deterministic transformations** — Lookup-based corrections were preferred over guesswork.
4. **Preserve valid records** — Invalid individual fields were corrected or nullified rather than unnecessarily deleting entire transactions.
5. **Standardize consistently** — Canonical values were established for dates, categories, locations, and statuses.
6. **Validate every major transformation** — Reconciliation and QA checks were incorporated into the workflow.
7. **Prepare for interoperability** — Cleaned data was exported in a format suitable for Excel, SQL, and Python.

---

## 🚀 Next Phase

The cleaned dataset serves as the foundation for the next stage of the Retail Orders End-to-End Analytics Pipeline.

### Planned Workflow

- **Phase 02 — SQL Analytics:** Data loading, schema design, business queries, KPI calculations, advanced SQL, and analytical insights.
- **Phase 03 — Python Analytics:** Data validation, exploratory data analysis, Pandas, NumPy, and statistical exploration.
- **Phase 04 — Power BI Dashboard:** KPI dashboards, business insights, trend analysis, and interactive reporting.
- **Phase 05 — End-to-End Integration:** Consolidation of the complete data analytics workflow.

---

## 👨‍💻 Author

**Aziz**

Aspiring Data Analyst | SQL | Python | Excel | Power BI

Focused on transforming raw data into meaningful insights through data cleaning, analytical thinking, business intelligence, and data-driven problem solving.

---

> **Clean data is not the final deliverable. It is the foundation of reliable analysis, meaningful insights, and better business decisions.**

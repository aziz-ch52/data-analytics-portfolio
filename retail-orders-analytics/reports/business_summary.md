# Executive Business Summary — Retail Orders End-to-End Analytics

**Prepared By:** Aziz Chharchhodawala  
**Project Scope:** End-to-End Retail Operations, Margin & Customer Analytics (`8,025` Cleaned Orders | `₹53.00M+` Net Revenue)  
**Tech Stack:** Microsoft Excel · Python (`pandas`, `numpy`) · MySQL (Star Schema & Window Functions) · Power BI & DAX  

---

## 1. Business Problem & Objective

A multi-category Indian e-commerce retailer processing over 8,000 orders across 10 states faced three critical visibility gaps:
1. **Unmonitored Margin Erosion:** Aggressive promotional discounting (up to 30%) was applied across categories without tracking whether discounts drove incremental order volume or simply cannibalized profit margins.
2. **Revenue Leakage from Returns & Cancellations:** Nearly **15%** of total order volume failed to convert into final retained revenue due to cancellations and product returns, yet management lacked visibility into which sub-categories or fulfillment bottlenecks triggered customer dissatisfaction.
3. **Fragmented, Unclean Operational Data:** Raw transaction logs suffered from duplicate order IDs, inconsistent category naming (`'UPI '` vs `'UPI'`), malformed timestamps, and missing customer demographics—preventing reliable reporting.

**Objective:** Build a reproducible, production-grade analytics pipeline from raw data ingestion to an executive 3-page Power BI decision dashboard capable of identifying revenue concentration risks, optimizing discount tiers, and reducing return leakage.

---

## 2. End-to-End Solution Architecture

Rather than relying on a single ad-hoc spreadsheet, the solution was engineered across four distinct analytical layers:

| Stage | Directory | Deliverable & Business Purpose |
| :--- | :--- | :--- |
| **1. Exploratory Profiling** | `01_excel_cleaning/` | Audited raw transaction logs, documented data anomalies (`cleaning_log.md`), and built baseline Pivot Tables to validate initial category and regional totals. |
| **2. Automated ETL Pipeline** | `02_python_cleaning/` | Engineered a modular Python script (`cleaning.py`) and validation notebook (`cleaning.ipynb`) that deduplicated `8,195` raw rows into `8,025` clean records, standardized `25` schema columns, and recalculated `gross_revenue`, `net_revenue`, and `delivery_days`. |
| **3. Relational Data Warehouse** | `03_sql/` | Modeled the flat dataset into a normalized **Star Schema** (`fact_orders`, `dim_customers`, `dim_products`) in MySQL and authored multi-tier analytical queries utilizing CTEs, `DENSE_RANK`, `LAG`, and `NTILE` RFM customer segmentation. |
| **4. Executive BI Reporting** | `04_power_bi/` | Designed a 3-page interactive Power BI dashboard (*Executive Summary*, *Product & Discount*, *Customers*) powered by explicit DAX measures (`Total Net Revenue`, `Discount Given`, `Return Rate %`, `Average Delivery Days`). |

---

## 3. Key Business Findings & Quantified Insights

### A. Top-Line & Revenue Concentration Risk (Pareto 80/20)
* **Headline Performance:** The business generated **₹58.62M** in Gross Revenue and **₹53.00M** in realized Net Revenue across **8,000+ orders** and **1,777 unique customers**, forfeiting **₹5.62M** (**9.58%**) in promotional discounts.
* **Single-Category Dependency:** **Electronics** generates **~75%** of total net revenue (**₹39.81M–₹40.29M**) with an Average Order Value (AOV) of **₹16,630**, roughly 5x higher than *Fashion* (₹3,313) and *Home & Kitchen* (₹3,242).
* **SKU Concentration:** Out of 30 catalog SKUs, just **9 products (30%) drive 80% of total revenue**, led by *Redmi Note 13* (₹11.36M), *Lenovo Ideapad Slim 3* (₹8.30M), *Samsung Galaxy M35* (₹7.89M), and *HP 15s Laptop* (₹7.27M).

### B. The Discount Trap (Margin Erosion Without Volume Lift)
* **Full-Price Resilience:** Orders with **0% discount** represent the single largest order tier (**2,883 orders**) and deliver the highest AOV (**₹7,249**), generating **₹20.90M** in net revenue with zero margin sacrifice.
* **Ineffective Deep Markdowns:** Deep discount brackets (**25% and 30%**) account for just **10.7%** of order volume (**858 orders**) while dragging AOV down to **₹5,589** and **₹5,042**, costing the business **₹1.72M** in direct margin without generating a compensatory spike in demand.
* **Optimal Promotional Tier:** A **10% discount** achieves the strongest commercial balance—driving **1,861 orders** and **₹13.18M** in net revenue while maintaining an AOV above **₹7,084**.

### C. Fulfillment Leakage & Customer Experience
* **14.64% Non-Retained Order Rate:** Combined cancellations (**7.49%**) and returns (**7.15%**) impact nearly 1 in 7 orders, locking up **~₹8.05M** in unretained or reversed gross order value.
* **Rating Collapse on Returns:** Delivered orders maintain a healthy average rating of **3.93 / 5.0**, whereas returned orders drop sharply to **1.53 / 5.0**.
* **High-Return Sub-Categories:** Return rates peak in *Home & Kitchen — Furnishing* (**8.95%**), *Beauty & Health — Skincare* (**8.55%**), and *Electronics — Laptops* (**8.33%**).

### D. Regional & Payment Dominance
* **Geographic Core:** **Gujarat** (**37.35%** | ₹20.02M) and **Maharashtra** (**20.01%** | ₹10.72M) together generate **57.36%** of national revenue, with Vadodara, Ahmedabad, Surat, and Mumbai acting as primary urban hubs.
* **Digital-First Checkout:** **UPI** leads all payment modes at **38.14%** of orders (**3,051 orders**), more than doubling **Cash on Delivery** (**16.98%** | 1,358 orders).
* **Strong Repeat Retention:** Customers average **4.50 orders per buyer**, signaling high repeat purchase velocity across the active user base.

---

## 4. Strategic Recommendations & Projected Business Impact

| Priority | Strategic Action | Target Area | Expected Commercial Impact |
| :--- | :--- | :--- | :--- |
| **1. High** | **Cap Site-Wide Discounts at 10%–15%** and eliminate blanket 25%–30% markdowns except on slow-moving long-tail inventory. | Pricing & Margin | Recovers **₹1.2M–₹1.7M** in direct gross margin annually without hurting core order volume. |
| **2. High** | **Deploy Pre-Dispatch QA & Enhanced Listing Specs** for *Furnishing*, *Skincare*, and high-ticket *Laptops*. | Operations & Returns | Cutting the 7.15% return rate by just 2 percentage points retains **~₹1.1M+** in realized net revenue. |
| **3. Medium** | **Bundle High-Margin Accessories at Checkout** (*Audio*, *Accessories*) alongside top 4 smartphone/laptop SKUs. | Merchandising | Diversifies revenue beyond core hardware and lifts cross-category AOV by **8%–12%**. |
| **4. Medium** | **Incentivize UPI Prepaid Conversion** with instant ₹50–₹100 checkout rewards to shift customers away from Cash on Delivery (16.98%). | Payments & Risk | Lowers COD-driven cancellations (currently 7.49%) and accelerates working capital settlement. |

---

## 5. Technical Highlights & Engineering Rigor

* **Data Integrity & Reproducibility:** Built an automated Python pipeline (`cleaning.py`) separating raw immutable data (`data/raw/`) from processed outputs (`data/cleaned/`), eliminating manual spreadsheet errors and ensuring 100% reproducible transformations.
* **Relational Modeling Over Flat Tables:** Normalized transactional data into a Star Schema (`01_schema.sql`) with primary/foreign key constraints and targeted indexes on `order_date`, `order_status`, `category`, and `state`.
* **Decision-Driven BI Design:** Structured the Power BI dashboard around executive Z-pattern visual hierarchy, dynamic DAX measures, and cross-filtering slicers—avoiding cluttered charts in favor of actionable KPIs and drill-down diagnostics.
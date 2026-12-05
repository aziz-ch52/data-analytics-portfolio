
# Power BI — DAX Measures Documentation

> **Project:** Retail Orders End-to-End Analytics Pipeline  
> **Module:** 04 — Power BI  
> **Report File:** `retail_dashboard.pbix`  
> **Source Table:** `'Retails Orders'`  
> **Dataset Size:** 8,000 records  
> **Language:** Data Analysis Expressions (DAX)

---

## 1. Overview

This document contains the complete reference of custom DAX measures developed for the Retail Orders Power BI dashboard.

These measures are used to calculate key performance indicators (KPIs), evaluate revenue performance, analyze discounts, measure customer activity, and monitor order fulfillment.

The dashboard consists of three analytical report pages:

1. Executive Summary
2. Product & Discount Analysis
3. Customer Analysis

All measures are designed to respond dynamically to report filters, slicers, and visual-level filter contexts.

---

## 2. DAX Measures Summary

A total of **9 custom DAX measures** are documented.

| No. | Measure               | Category            |   Overall Value |
|----:|-----------------------|---------------------|----------------:|
|  01 | Total Net Revenue     | Revenue             |  ₹52,998,421.20 |
|  02 | Total Gross Revenue   | Revenue             |  ₹58,621,716.00 |
|  03 | Discount Given        | Revenue             |   ₹5,623,294.80 |
|  04 | Average Discount %    | Discount            |            9.4% |
|  05 | Total Orders          | Transaction         |           8,000 |
|  06 | Total Customers       | Customer            |           1,777 |
|  07 | Return Rate %         | Operations          |          14.64% |
|  08 | Average Delivery Days | Operations          | Refer to Report |
|  09 | Average Rating        | Customer Experience | Refer to Report |

---

# 3. Core Revenue & Margin Measures

## 3.1 Total Net Revenue

**Description:** Calculates total realized revenue after applying order-level discounts.

```dax
Total Net Revenue =
SUM('Retails Orders'[net_revenue])
```

**Measure Properties:**

| Property        | Value          |
|-----------------|----------------|
| Data Type       | Currency       |
| Currency Symbol | ₹              |
| Decimal Places  | 2              |
| Display Value   | ₹53.00M        |
| Exact Value     | ₹52,998,421.20 |

**Business Purpose:**

Measures actual revenue generated after promotional discounts. It is the primary revenue KPI used to evaluate overall business performance.

**Used In:**
- Executive Summary — KPI Card
- Executive Summary — Monthly Revenue Trend
- Product & Discount — KPI Card
- Product & Discount — Top Products
- Customers — Age and City Analysis

---

## 3.2 Total Gross Revenue

**Description:** Calculates total pre-discount revenue from retail transactions.

```dax
Total Gross Revenue =
SUM('Retails Orders'[gross revenue])
```

**Measure Properties:**

| Property        | Value          |
|-----------------|----------------|
| Data Type       | Currency       |
| Currency Symbol | ₹              |
| Decimal Places  | 2              |
| Display Value   | ₹58.62M        |
| Exact Value     | ₹58,621,716.00 |

**Business Purpose:**

Represents the total transaction value before promotional discounts. It provides a baseline for evaluating discount expenditure and realized revenue.

**Used In:**
- Product & Discount — KPI Card
- Product & Discount — Category Revenue Breakdown
- Product & Discount — Sub-Category Analysis

---

## 3.3 Discount Given

**Description:** Calculates the total revenue reduction resulting from promotional discounts.

```dax
Discount Given =
[Total Gross Revenue] - [Total Net Revenue]
```

**Measure Properties:**

| Property        | Value         |
|-----------------|---------------|
| Data Type       | Currency      |
| Currency Symbol | ₹             |
| Decimal Places  | 2             |
| Display Value   | ₹5.62M        |
| Exact Value     | ₹5,623,294.80 |

**Calculation Logic:**

Discount Given = Total Gross Revenue − Total Net Revenue

**Business Purpose:**

Measures the financial impact of promotional discounts on overall revenue.

**Used In:**
- Executive Summary — KPI Card
- Product & Discount — KPI Card

---

## 3.4 Average Discount %

**Description:** Calculates the average discount percentage applied across the selected transactions.

```dax
Average Discount % =
AVERAGE('Retails Orders'[discount])
```

**Measure Properties:**

| Property       | Value      |
|----------------|------------|
| Data Type      | Percentage |
| Decimal Places | 1          |
| Overall Value  | 9.4%       |

**Business Purpose:**

Evaluates the average promotional discount applied to retail transactions. This measure helps assess discounting patterns and promotional strategies.

**Used In:**
- Product & Discount — KPI Card

---

# 4. Volume & Customer Measures

## 4.1 Total Orders

**Description:** Counts the distinct order transactions within the current filter context.

```dax
Total Orders =
DISTINCTCOUNT('Retails Orders'[order_id])
```

**Measure Properties:**

| Property       | Value        |
|----------------|--------------|
| Data Type      | Whole Number |
| Display Format | #,##0        |
| Overall Value  | 8,000        |
| Card Display   | 8K           |

**Business Purpose:**

Measures total transaction volume and provides an overview of retail order activity.

**Used In:**
- Executive Summary — KPI Card
- Executive Summary — Monthly Trend
- Product & Discount — Discount Impact Chart
- Customers — KPI Card
- Customers — Payment Method Analysis
- Customers — Delivery Analysis

---

## 4.2 Total Customers

**Description:** Counts unique customer IDs placing orders within the selected filter context.

```dax
Total Customers =
DISTINCTCOUNT('Retails Orders'[customer_id])
```

**Measure Properties:**

| Property          | Value        |
|-------------------|--------------|
| Data Type         | Whole Number |
| Display Format    | #,##0        |
| Overall Value     | 1,777        |
| Gujarat Customers | 629          |

**Business Purpose:**

Measures the unique customer base represented in the retail transaction dataset.

**Used In:**
- Customers — KPI Card
- Customers — Gender Distribution Donut Chart

---

# 5. Operational & Fulfillment Measures

## 5.1 Return Rate %

**Description:** Calculates the percentage of records classified as either Returned or Cancelled relative to total records in the current filter context.

```dax
Return Rate % =
DIVIDE(
    CALCULATE(
        COUNTROWS('Retails Orders'),
        'Retails Orders'[order_status]
            IN {"Returned", "Cancelled"}
    ),
    COUNTROWS('Retails Orders'),
    0
)
```

**Measure Properties:**

| Property       | Value      |
|----------------|------------|
| Data Type      | Percentage |
| Decimal Places | 2          |
| Overall Value  | 14.64%     |

**Calculation Logic:**

- Numerator: Count of returned and cancelled records.
- Denominator: Total records in the current filter context.
- `DIVIDE()`: Handles division by zero by returning 0.

**Business Purpose:**

Measures the proportion of transactions that did not result in a completed order due to returns or cancellations.

**Used In:**
- Executive Summary — KPI Card

---

## 5.2 Average Delivery Days

**Description:** Calculates the average delivery turnaround time across the selected retail transactions.

```dax
Average Delivery Days =
AVERAGE('Retails Orders'[delivery_days])
```

**Measure Properties:**

| Property       | Value                      |
|----------------|----------------------------|
| Data Type      | Decimal Number             |
| Decimal Places | 2                          |
| Overall Value  | Refer to Power BI KPI Card |

**Business Purpose:**

Evaluates average order delivery time and helps monitor fulfillment efficiency.

**Used In:**
- Customers — KPI Card

---

## 5.3 Average Rating

**Description:** Calculates the average customer rating across the selected transactions.

```dax
Average Rating =
AVERAGE('Retails Orders'[rating])
```

**Measure Properties:**

| Property       | Value                      |
|----------------|----------------------------|
| Data Type      | Decimal Number             |
| Decimal Places | 2                          |
| Overall Value  | Refer to Power BI KPI Card |

**Business Purpose:**

Measures the average customer feedback score and provides an indicator of customer experience.

**Used In:**
- Customers — KPI Card
- Customers — Delivery Days vs. Rating Chart

---

# 6. Dashboard Page Mapping

The following table maps each custom DAX measure to its corresponding Power BI report page and visualizations.

| DAX Measure           | Executive Summary | Product & Discount | Customers |
|-----------------------|:-----------------:|:------------------:|:---------:|
| Total Net Revenue     |         ✓         |         ✓          |     ✓     |
| Total Gross Revenue   |         —         |         ✓          |     —     |
| Discount Given        |         ✓         |         ✓          |     —     |
| Average Discount %    |         —         |         ✓          |     —     |
| Total Orders          |         ✓         |         ✓          |     ✓     |
| Total Customers       |         —         |         —          |     ✓     |
| Return Rate %         |         ✓         |         —          |     —     |
| Average Delivery Days |         —         |         —          |     ✓     |
| Average Rating        |         —         |         —          |     ✓     |

### Report Screenshot References

| Report Page        | Screenshot                             |
|--------------------|----------------------------------------|
| Executive Summary  | `screenshots/01_executive_summary.jpg` |
| Product & Discount | `screenshots/02_product_discount.jpg`  |
| Customers          | `screenshots/03_customers.jpg`         |

---

# 7. DAX Functions Used

The following built-in DAX functions are used in the documented measures.

| Function          | Description                                                      | Application                    |
|-------------------|------------------------------------------------------------------|--------------------------------|
| `SUM()`           | Adds values from a column                                        | Revenue calculations           |
| `AVERAGE()`       | Calculates arithmetic mean                                       | Discount, delivery and ratings |
| `DISTINCTCOUNT()` | Counts unique values                                             | Orders and customers           |
| `CALCULATE()`     | Evaluates an expression in modified filter context               | Return Rate                    |
| `COUNTROWS()`     | Counts rows in a table                                           | Return Rate                    |
| `DIVIDE()`        | Performs division with an alternate result for zero denominators | Return Rate                    |

---

# 8. Filter Context & Dynamic Calculations

The DAX measures are designed to work with Power BI's filter context.

This enables the report to recalculate KPI values dynamically when users interact with slicers, filters, and visual selections.

**Examples:**

- Selecting a particular city updates customer and revenue metrics.
- Selecting a product category changes the corresponding revenue and discount analysis.
- Filtering by order status changes the relevant transaction analysis.
- Selecting a specific period updates time-based revenue and order metrics.

This functionality enables interactive exploration of retail business performance.

---

# 9. Data Validation & Technical Considerations

The following points should be considered when maintaining or modifying the DAX measures.

1. **Table Reference:** All measures reference the `'Retails Orders'` table.
2. **Column Names:** Column names must match the Power BI data model exactly.
3. **Data Types:** Revenue, discount, delivery days, and ratings must have appropriate numeric data types.
4. **Currency Formatting:** Revenue measures use Indian Rupee formatting.
5. **Percentage Formatting:** Percentage measures must use the correct underlying decimal representation.
6. **Distinct Counting:** `DISTINCTCOUNT()` is used for order and customer identification.
7. **Division Handling:** `DIVIDE()` prevents errors when the denominator is zero.
8. **Blank Values:** `AVERAGE()` excludes blank values from its calculation.

**Important Calculation Note — Return Rate:**

The current Return Rate measure uses `COUNTROWS()` rather than `DISTINCTCOUNT(order_id)`.

Therefore, it calculates the percentage of returned and cancelled records, not necessarily the percentage of distinct returned or cancelled orders.

Because the dataset contains 8,000 unique order records, the distinction does not affect the overall result if each order has exactly one row. However, this assumption should be checked before reusing the measure with a different dataset.

---

# 10. Conclusion

The nine custom DAX measures form the calculation foundation of the Retail Orders Power BI dashboard.

They support the analysis of:

- Revenue generation and discount expenditure.
- Transaction volume and customer distribution.
- Order returns and cancellations.
- Delivery performance and customer ratings.

Together, these measures provide a consistent and reusable calculation layer across all three report pages.

This document serves as the technical reference for maintaining, validating, and extending the Power BI dashboard.

---

**Project:** Retail Orders End-to-End Analytics Pipeline  
**Module:** 04 — Power BI  
**Documentation:** `dax_measures.md`  
**Power BI Report:** `retail_dashboard.pbix`

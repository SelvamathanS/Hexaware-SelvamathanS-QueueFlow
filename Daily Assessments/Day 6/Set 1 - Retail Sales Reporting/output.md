# Day 6 – Set 1: Retail Sales Reporting (`output.md`)

Expected result sets for [reports.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/reports.sql) and [reports.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/reports.js) using reference date `@AsOfDate = 2026-10-14`.

> All numerical outputs below were verified by running the equivalent schema, seed rows, and queries through SQLite/Python locally; SQL Server 2025 T-SQL date/string formatting functions (`FORMAT`, `DATEDIFF`, `UPPER`, `CONCAT`, `ROUND`) match the documented expressions.

## SQL Server 2025 Expected Results

### Query 1 – Top-5 Products by Revenue (Paid Orders)

| product_id | product_name | category | units_sold | revenue |
| --- | --- | --- | --- | --- |
| 103 | Mechanical Keyboard | Electronics | 4 | 14000.00 |
| 101 | Noise-Cancelling Headphones | Electronics | 3 | 12000.00 |
| 106 | Smart Fitness Band | Electronics | 3 | 7500.00 |
| 104 | Electric Kettle 1.5L | Appliances | 4 | 7200.00 |
| 102 | USB-C Fast Charger 65W | Accessories | 4 | 6000.00 |

### Query 2 – Month-Wise Sales (Paid Orders)

| sales_month | paid_orders | total_sales |
| --- | --- | --- |
| 2026-07 | 3 | 13900.00 |
| 2026-08 | 4 | 21000.00 |
| 2026-09 | 3 | 11500.00 |
| 2026-10 | 2 | 7300.00 |

*(Total paid revenue across all 12 paid orders: **53,700.00**)*

### Query 3 – Customers with More Than Three Orders (`HAVING`)

| customer_id | full_name | city | order_count |
| --- | --- | --- | --- |
| 1 | Arjun Menon | Chennai | 4 |
| 2 | Priya Nair | Bengaluru | 4 |

### Query 4 – Average Basket Value per City (Paid Orders)

| city | paid_orders | avg_basket_value |
| --- | --- | --- |
| Mumbai | 2 | 7000.00 |
| Chennai | 6 | 4300.00 |
| Bengaluru | 4 | 3475.00 |

### Query 5 – Orders Without Payment (`LEFT JOIN`)

| order_id | customer_name | order_date | order_status | order_amount |
| --- | --- | --- | --- | --- |
| 1009 | Priya Nair | 2026-09-09 | PendingPayment | 4000.00 |
| 1014 | Meera Patel | 2026-10-10 | PendingPayment | 1600.00 |

### Query 6 – Customers with No Orders

| customer_id | full_name | city | joined_date |
| --- | --- | --- | --- |
| 8 | Sneha Reddy | Hyderabad | 2026-08-30 |

### Query 7 – Product-Category Revenue Share (Paid Orders)

| category | category_revenue | revenue_share_pct |
| --- | --- | --- |
| Electronics | 33500.00 | 62.38 |
| Accessories | 9000.00 | 16.76 |
| Appliances | 7200.00 | 13.41 |
| Apparel | 4000.00 | 7.45 |

### Query 8 – Day with the Highest Sales (Paid Orders)

| order_date | orders_count | daily_sales |
| --- | --- | --- |
| 2026-08-10 | 2 | 13500.00 |

### Query 9 – Customer-Friendly Summary (`UPPER`, `CONCAT`, `DATEDIFF`, `FORMAT`, `ROUND`)

| customer_name_upper | display_label | days_since_joined | last_order_formatted | total_spend |
| --- | --- | --- | --- | --- |
| ARJUN MENON | CHE - Arjun Menon | 583 | 01 Oct 2026 | 18400.00 |
| PRIYA NAIR | BEN - Priya Nair | 486 | 04 Oct 2026 | 10300.00 |
| ROHAN KULKARNI | MUM - Rohan Kulkarni | 279 | 10 Aug 2026 | 8500.00 |
| KARTHIK IYER | CHE - Karthik Iyer | 389 | 15 Sep 2026 | 7400.00 |
| AMIT VERMA | MUM - Amit Verma | 196 | 22 Sep 2026 | 5500.00 |
| DIVYA SHARMA | BEN - Divya Sharma | 242 | 02 Sep 2026 | 3600.00 |

### Query 10 – NULL Behaviour in `COUNT(*)`, `COUNT(column)`, and `AVG`

| total_customers | non_null_loyalty_count | sum_loyalty_points | avg_ignoring_nulls | avg_treating_null_as_zero |
| --- | --- | --- | --- | --- |
| 8 | 6 | 3600 | 600.00 | 450.00 |

**Explanation with Seed Data Example:**
Customers `6` (*Amit Verma*) and `8` (*Sneha Reddy*) have `NULL` for `loyalty_points`, while the remaining 6 customers hold `1200 + 800 + 600 + 400 + 500 + 100 = 3600` points:
- `COUNT(*)` counts **every row**, returning `8`.
- `COUNT(loyalty_points)` skips `NULL` values, returning `6`.
- `AVG(loyalty_points)` divides the sum (`3600`) by only the **non-NULL count** (`6`), yielding `600.00`.
- Wrapping with `COALESCE(loyalty_points, 0)` turns missing values into `0`, so the denominator becomes `8` and the mean drops to `3600 / 8 = 450.00`.

---

## MongoDB 8.0 Expected Pipeline Results (`reports.js`)

### Pipeline 1 – Month-Wise Sales

| _id (sales_month) | paid_orders | total_sales |
| --- | --- | --- |
| 2026-07 | 3 | 13900 |
| 2026-08 | 4 | 21000 |
| 2026-09 | 3 | 11500 |
| 2026-10 | 2 | 7300 |

### Pipeline 2 – Top 5 Products by Revenue

| _id.product_id | _id.product_name | units_sold | revenue |
| --- | --- | --- | --- |
| 103 | Mechanical Keyboard | 4 | 14000 |
| 101 | Noise-Cancelling Headphones | 3 | 12000 |
| 106 | Smart Fitness Band | 3 | 7500 |
| 104 | Electric Kettle 1.5L | 4 | 7200 |
| 102 | USB-C Fast Charger 65W | 4 | 6000 |

### Pipeline 3 – Average Basket Value per City

| city | paid_orders | avg_basket_value |
| --- | --- | --- |
| Mumbai | 2 | 7000 |
| Chennai | 6 | 4300 |
| Bengaluru | 4 | 3475 |

# Day 6 – Set 3: Telecom Usage and Billing Reporting (`output.md`)

Purpose and expected result sets for [reports.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/reports.sql) and [reports.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/reports.js) using reference date `@AsOfDate = 2026-10-14`.

## SQL Server 2025 Expected Results

### Query 1 – Total Call Minutes per Plan
*Purpose:* Measures aggregate voice consumption across each tariff plan, including plans with zero-usage subscribers.

| plan_name | total_call_minutes |
| --- | --- |
| Unlimited 799 | 1380 |
| Value 499 | 955 |
| Enterprise 1299 | 800 |
| Basic 299 | 430 |

### Query 2 – Subscribers Exceeding Their Data Limit
*Purpose:* Identifies customers whose cumulative September 2026 data usage exceeds their plan allowance for overage billing or upsell outreach.

| subscriber_id | full_name | plan_name | data_limit_gb | total_data_used_gb | overage_gb |
| --- | --- | --- | --- | --- | --- |
| 2 | Deepa Krishnan | Value 499 | 50.00 | 60.00 | 10.00 |
| 8 | Pooja Mehta | Basic 299 | 20.00 | 27.00 | 7.00 |
| 1 | Arun Prakash | Basic 299 | 20.00 | 25.00 | 5.00 |

### Query 3 – Month-Wise Revenue
*Purpose:* Tracks monthly billed revenue against actually collected cash revenue to monitor receivables.

| bill_month | billed_revenue | collected_revenue |
| --- | --- | --- |
| 2026-08 | 2895.00 | 2396.00 |
| 2026-09 | 5242.00 | 4494.00 |
| 2026-10 | 598.00 | 299.00 |

### Query 4 – Invoices Overdue by More Than 15 Days
*Purpose:* Flags unpaid accounts requiring collections follow-up as of `2026-10-14`.

| invoice_id | subscriber_name | due_date | days_overdue | amount |
| --- | --- | --- | --- | --- |
| 4 | Rohan Deshpande | 2026-08-20 | 55 | 499.00 |
| 6 | Arun Prakash | 2026-09-20 | 24 | 349.00 |
| 11 | Pooja Mehta | 2026-09-20 | 24 | 399.00 |

### Query 5 – Subscribers with No Usage
*Purpose:* Detects inactive or newly activated SIMs with zero rows in `call_records` (`LEFT JOIN ... IS NULL`).

| subscriber_id | msisdn | full_name | circle | activated_date |
| --- | --- | --- | --- | --- |
| 11 | 9811100011 | Manish Kapoor | North | 2026-09-20 |
| 12 | 9840100012 | Shruti Nair | South | 2026-09-25 |

### Query 6 – Average Revenue per User (ARPU) by Circle
*Purpose:* Compares billed revenue intensity across telecom circles.

| circle | subscriber_count | total_billed | arpu |
| --- | --- | --- | --- |
| South | 5 | 4142.00 | 828.40 |
| West | 4 | 2996.00 | 749.00 |
| North | 3 | 1597.00 | 532.33 |

### Query 7 – Plan Popularity
*Purpose:* Shows subscriber distribution and percentage share per tariff plan.

| plan_name | subscriber_count | share_pct |
| --- | --- | --- |
| Basic 299 | 4 | 33.33 |
| Value 499 | 4 | 33.33 |
| Unlimited 799 | 3 | 25.00 |
| Enterprise 1299 | 1 | 8.33 |

### Query 8 – Top-10 Data Consumers
*Purpose:* Ranks the heaviest data users for capacity planning and retention offers.

| subscriber_id | full_name | circle | total_data_gb |
| --- | --- | --- | --- |
| 7 | Karan Shah | West | 180.00 |
| 9 | Amit Singh | North | 92.00 |
| 6 | Neha Kulkarni | West | 88.00 |
| 3 | Senthil Kumar | South | 75.00 |
| 2 | Deepa Krishnan | South | 60.00 |
| 5 | Rohan Deshpande | West | 42.00 |
| 10 | Ritu Sharma | North | 38.00 |
| 4 | Vani Sundaram | South | 30.00 |
| 8 | Pooja Mehta | West | 27.00 |
| 1 | Arun Prakash | South | 25.00 |

### Query 9 – Formatted Invoice Numbers and Due-Date Status
*Purpose:* Produces customer-facing invoice references (`INV-YYYYMM-NNNN`), uppercase circle codes, formatted due dates, and dynamic overdue/paid labels.

| formatted_invoice_no | circle_code | due_date_label | due_status | amount |
| --- | --- | --- | --- | --- |
| INV-202608-0001 | SOUTH | 20 Aug 2026 | Paid | 299.00 |
| INV-202608-0002 | SOUTH | 20 Aug 2026 | Paid | 499.00 |
| INV-202608-0003 | SOUTH | 20 Aug 2026 | Paid | 799.00 |
| INV-202608-0004 | WEST | 20 Aug 2026 | Overdue (55d) | 499.00 |
| INV-202608-0005 | WEST | 20 Aug 2026 | Paid | 799.00 |
| INV-202609-0006 | SOUTH | 20 Sep 2026 | Overdue (24d) | 349.00 |
| INV-202609-0007 | SOUTH | 20 Sep 2026 | Paid | 599.00 |
| INV-202609-0008 | SOUTH | 20 Sep 2026 | Paid | 799.00 |
| INV-202609-0009 | SOUTH | 20 Sep 2026 | Paid | 499.00 |
| INV-202609-0010 | WEST | 20 Sep 2026 | Paid | 1299.00 |
| INV-202609-0011 | WEST | 20 Sep 2026 | Overdue (24d) | 399.00 |
| INV-202609-0012 | NORTH | 20 Sep 2026 | Paid | 799.00 |
| INV-202609-0013 | NORTH | 20 Sep 2026 | Paid | 499.00 |
| INV-202610-0014 | NORTH | 20 Oct 2026 | Due Soon | 299.00 |
| INV-202610-0015 | SOUTH | 20 Oct 2026 | Paid | 299.00 |

### Query 10 – NULL Effect on `SUM` and `AVG`

| total_subscribers | active_subscribers_non_null | sum_minutes_ignores_null | avg_over_10_non_null | avg_over_all_12_with_zero |
| --- | --- | --- | --- | --- |
| 12 | 10 | 3565 | 356.50 | 297.08 |

**Explanation:**
After `LEFT JOIN dbo.call_records`, subscribers `11` (*Manish Kapoor*) and `12` (*Shruti Nair*) have **no usage rows**, so `SUM(cr.duration_minutes)` evaluates to `NULL` for each of them:
- **`SUM`**: Ignores `NULL` entries, returning the total over the 10 active users (`3565`). If *all* rows in a group were `NULL`, `SUM` would return `NULL` (so use `COALESCE(SUM(...), 0)` when displaying `0` in reports).
- **`AVG`**: Excludes `NULL` rows from **both** numerator and denominator, computing `3565 / 10 = 356.50`. Coalescing missing usage to `0` includes all 12 subscribers, yielding `3565 / 12 = 297.08` minutes per subscriber.

---

## MongoDB 8.0 Expected Pipeline Results (`reports.js`)

### Pipeline 1 – Hourly Usage (UTC Hour)

| _id (UTC hour) | event_count | total_data_mb | total_session_sec |
| --- | --- | --- | --- |
| 8 | 3 | 370 | 1320 |
| 9 | 4 | 890 | 2340 |
| 10 | 5 | 640 | 1740 |

### Pipeline 2 – Average Session Length (Seconds)

| event_type | events | avg_session_sec |
| --- | --- | --- |
| DATA | 9 | 506.67 |
| VOICE | 3 | 280.00 |

### Pipeline 3 – Busiest Cell Tower

| _id (tower_id) | event_count | total_data_mb |
| --- | --- | --- |
| TWR-CHN-01 | 5 | 770 |

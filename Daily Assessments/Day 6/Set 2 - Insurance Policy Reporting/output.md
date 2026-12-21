# Day 6 – Set 2: Insurance Policy Reporting (`output.md`)

Expected result sets for [reports.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/reports.sql) and [reports.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/reports.js) using reference date `@AsOfDate = 2026-10-14`.

## SQL Server 2025 Expected Results

### Query 1 – Policies Expiring in the Next 30 Days (`2026-10-14` to `2026-11-13`)

| policy_number | customer_name | product_name | end_date | days_to_expiry |
| --- | --- | --- | --- | --- |
| POL-2025-100001 | Kavya Raman | Term Life Shield | 2026-10-25 | 11 |
| POL-2025-100002 | Nikhil Rao | Family Health Plus | 2026-11-05 | 22 |
| POL-2025-100003 | Sonia Desai | Motor Comprehensive | 2026-11-12 | 29 |

### Query 2 – Premium Collected per Product

| product_id | product_name | total_premium_collected |
| --- | --- | --- |
| 20 | Family Health Plus | 154000.00 |
| 30 | Motor Comprehensive | 48000.00 |
| 40 | Home Protect Max | 30000.00 |
| 10 | Term Life Shield | 27000.00 |

### Query 3 – Customers with More Than One Active Policy

| customer_id | full_name | active_policy_count | total_annual_premium |
| --- | --- | --- | --- |
| 4 | Rajeshwari Iyer | 2 | 46000.00 |
| 2 | Nikhil Rao | 2 | 39000.00 |
| 1 | Kavya Raman | 2 | 30000.00 |

### Query 4 – Claim Ratio per Product

| product_name | total_premium | total_claims | claim_ratio_pct |
| --- | --- | --- | --- |
| Family Health Plus | 154000.00 | 72000.00 | 46.75 |
| Motor Comprehensive | 48000.00 | 20000.00 | 41.67 |
| Term Life Shield | 27000.00 | 0.00 | 0.00 |
| Home Protect Max | 30000.00 | 0.00 | 0.00 |

### Query 5 – Policies Without Claims

| policy_number | customer_name | product_name | status |
| --- | --- | --- | --- |
| POL-2025-100001 | Kavya Raman | Term Life Shield | Active |
| POL-2026-200004 | Nikhil Rao | Term Life Shield | Active |
| POL-2026-200006 | Harish Kulkarni | Home Protect Max | Active |
| POL-2026-200008 | Rajeshwari Iyer | Motor Comprehensive | Active |
| POL-2026-200010 | Vivek Malhotra | Family Health Plus | Active |
| POL-2025-100011 | Sonia Desai | Home Protect Max | Expired |
| POL-2026-200012 | Kavya Raman | Family Health Plus | Active |

### Query 6 – Average Premium by Customer Age Band

| age_band | policy_count | avg_annual_premium |
| --- | --- | --- |
| 18-29 | 3 | 14666.67 |
| 30-44 | 4 | 16750.00 |
| 45-59 | 3 | 22000.00 |
| 60+ | 2 | 41000.00 |

### Query 7 – Monthly New Policies

| start_month | new_policies | written_premium |
| --- | --- | --- |
| 2025-09 | 1 | 10000.00 |
| 2025-10 | 1 | 12000.00 |
| 2025-11 | 2 | 42000.00 |
| 2026-07 | 2 | 45000.00 |
| 2026-08 | 2 | 62000.00 |
| 2026-09 | 2 | 30000.00 |
| 2026-10 | 2 | 58000.00 |

### Query 8 – Top-5 Agents by Premium Collected

| agent_id | agent_name | region | total_premium_collected |
| --- | --- | --- | --- |
| 1 | Deepak Nair | South | 78000.00 |
| 4 | Anjali Verma | North | 60000.00 |
| 3 | Ramesh Babu | South | 44000.00 |
| 5 | Suresh Patil | West | 34000.00 |
| 2 | Swati Sharma | West | 33000.00 |

### Query 9 – Masked Policy Numbers & Policy Tenure Band

| masked_policy_number | full_name | policy_age_days | policy_age_band | status |
| --- | --- | --- | --- | --- |
| POL-2025-****01 | Kavya Raman | 354 | Seasoned (90-364d) | Active |
| POL-2025-****02 | Nikhil Rao | 343 | Seasoned (90-364d) | Active |
| POL-2025-****03 | Sonia Desai | 336 | Seasoned (90-364d) | Active |
| POL-2026-****04 | Nikhil Rao | 96 | Seasoned (90-364d) | Active |
| POL-2026-****05 | Rajeshwari Iyer | 84 | New (<90d) | Active |
| POL-2026-****06 | Harish Kulkarni | 70 | New (<90d) | Active |
| POL-2026-****07 | Gopalakrishnan S | 56 | New (<90d) | Active |
| POL-2026-****08 | Rajeshwari Iyer | 40 | New (<90d) | Active |
| POL-2026-****09 | Aarti Joshi | 26 | New (<90d) | Active |
| POL-2026-****10 | Vivek Malhotra | 12 | New (<90d) | Active |
| POL-2025-****11 | Sonia Desai | 408 | Renewal Cohort (365d+) | Expired |
| POL-2026-****12 | Kavya Raman | 6 | New (<90d) | Active |

### Query 10 – `WHERE` vs `HAVING` Demonstration

| agent_name | active_policies_sold | active_annual_premium |
| --- | --- | --- |
| Deepak Nair | 3 | 78000.00 |
| Anjali Verma | 2 | 60000.00 |
| Ramesh Babu | 2 | 44000.00 |

**Difference between `WHERE` and `HAVING` (Query 10):**
- `WHERE p.status = 'Active'` executes **before** `GROUP BY`. It filters individual policy rows so expired policy `POL-2025-100011` (agent *Lakshmi Menon*) is excluded before any totals are computed.
- `HAVING SUM(p.annual_premium) >= 40000` executes **after** `GROUP BY`. It filters aggregated agent groups—so *Suresh Patil* (`34,000.00`) and *Swati Sharma* (`33,000.00`) are removed only after summing their active policies. Aggregate functions like `SUM(...)` are not allowed in `WHERE`.

---

## MongoDB 8.0 Expected Pipeline Results (`reports.js`)

### Pipeline 1 – Claims per Status

| _id (status) | claim_count |
| --- | --- |
| Settled | 5 |
| UnderReview | 2 |
| Approved | 1 |
| Rejected | 1 |

### Pipeline 2 – Average Settlement Time (Days)

| settled_claims | avg_settlement_days |
| --- | --- |
| 5 | 10.00 |

*(Individual settlement durations: 10, 14, 6, 12, and 8 days -> average = `50 / 5 = 10.00` days.)*

### Pipeline 3 – Top 3 Damage Categories

| _id (damage_category) | claim_count |
| --- | --- |
| Hospitalisation | 4 |
| Collision | 2 |
| Theft | 1 |

*(Note: `Theft`, `WaterDamage`, and `Windshield` tie at `1`; sorting by `{ _id: 1 }` picks `Theft` deterministically as the third entry.)*

# Day 8 — Set 3: Retail Inventory Reservation (Notes)

> **Target runtimes:** SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh`).  
> Rollback math, correlated subquery, Top-3 CTE, and `LAG`/`LEAD` outputs were verified locally via Python 3.11 + SQLite 3.45.1.

## 1. Rollback Proof Table (`reservation.sql`)

| Test Case | Operation | `SKU-101` (`Laptop Air`) | `SKU-102` (`Headphones`) | `SKU-201` (`Air Fryer`) | `Orders` Count | Outcome |
|-----------|-----------|--------------------------|--------------------------|-------------------------|----------------|---------|
| Initial Seed | Baseline | `10` | `4` | `6` | `0` | Ready |
| Test 1 | Valid reserve (`SKU-101 × 2`, `SKU-201 × 1`) | **`8`** | `4` | **`5`** | **`1`** | `COMMIT` |
| Test 2 | Reserve (`SKU-101 × 1` OK, `SKU-102 × 10` fails!) | **`8`** *(restored!)* | **`4`** | **`5`** | **`1`** *(no order 2)* | Full `ROLLBACK` |

## 2. Correlated Subquery Output (Post-Reservation: Stock Below Category Average)

| product_id | category_name | product_name | stock_qty | category_avg_stock |
|------------|---------------|--------------|-----------|--------------------|
| 9 | Apparel | Denim Jacket | 5 | 19.00 |
| 11 | Apparel | Chino Pants | 14 | 19.00 |
| 2 | Electronics | Noise Headphones | 4 | 11.50 |
| 1 | Electronics | Laptop Air | 8 | 11.50 |
| 4 | Electronics | Webcam HD | 9 | 11.50 |
| 5 | Home | Air Fryer | 5 | 15.75 |
| 8 | Home | Coffee Press | 10 | 15.75 |

## 3. Top 3 Products per Category by Total Revenue (`rank_report.sql`)

| category_name | rn | product_id | product_name | total_revenue |
|---------------|----|------------|--------------|---------------|
| Apparel | 1 | 9 | Denim Jacket | 245,000.00 |
| Apparel | 2 | 10 | Linen Shirt | 170,000.00 |
| Apparel | 3 | 11 | Chino Pants | 136,800.00 |
| Electronics | 1 | 1 | Laptop Air | 1,170,000.00 |
| Electronics | 2 | 2 | Noise Headphones | 600,000.00 |
| Electronics | 3 | 3 | USB-C Hub | 292,500.00 |
| Home | 1 | 5 | Air Fryer | 480,000.00 |
| Home | 2 | 6 | Blender Pro | 202,500.00 |
| Home | 3 | 7 | Desk Lamp | 139,500.00 |

*(Excluded 4th-ranked items: `Wool Scarf` in Apparel, `Webcam HD` in Electronics, `Coffee Press` in Home.)*

## 4. Sample `LAG` / `LEAD` Month-on-Month Change (`rank_report.sql`)

| product_name | sales_month | revenue | prev_rev | mom_change | next_rev | next_change |
|--------------|-------------|---------|----------|------------|----------|-------------|
| Laptop Air | 2026-08 | 325,000.00 | `NULL` | `NULL` | 455,000.00 | `+130,000.00` |
| Laptop Air | 2026-09 | 455,000.00 | 325,000.00 | `+130,000.00` | 390,000.00 | `-65,000.00` |
| Laptop Air | 2026-10 | 390,000.00 | 455,000.00 | `-65,000.00` | `NULL` | `NULL` |
| Noise Headphones | 2026-08 | 160,000.00 | `NULL` | `NULL` | 200,000.00 | `+40,000.00` |
| Noise Headphones | 2026-09 | 200,000.00 | 160,000.00 | `+40,000.00` | 240,000.00 | `+40,000.00` |
| Noise Headphones | 2026-10 | 240,000.00 | 200,000.00 | `+40,000.00` | `NULL` | `NULL` |
| Air Fryer | 2026-08 | 135,000.00 | `NULL` | `NULL` | 165,000.00 | `+30,000.00` |
| Air Fryer | 2026-09 | 165,000.00 | 135,000.00 | `+30,000.00` | 180,000.00 | `+15,000.00` |
| Air Fryer | 2026-10 | 180,000.00 | 165,000.00 | `+15,000.00` | `NULL` | `NULL` |

## 5. MongoDB: Single-Document Atomic Update vs Multi-Document Transaction

| Requirement | Single-Document Atomic (`$inc` + filter) | Multi-Document Transaction (`session.startTransaction()`) |
|-------------|------------------------------------------|-----------------------------------------------------------|
| Reserve **one SKU** stock only | **Preferred** — atomic, lock-free on standalone or replica set, minimal latency (`stock_update.js`). | Overkill — adds oplog/snapshot overhead for no benefit. |
| Reserve **multiple SKUs** atomically (all-or-nothing) | Cannot guarantee rollback of SKU-1 if SKU-2 fails. | **Required** — guarantees all SKUs decrement or none do. |
| Decrement stock **and** insert `orders` + `payments` doc together | Cannot span collections atomically. | **Required** (unless using a saga / compensation pattern). |
| Release stock on payment failure (separate request later) | Safe atomic `updateOne({ sku }, { $inc: { stock_qty: +qty } })` with idempotency key. | Only needed if order status + payment status + stock must change in one atomic commit. |

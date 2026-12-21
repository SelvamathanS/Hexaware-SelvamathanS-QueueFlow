# Day 8 — Set 1: Bank Funds Transfer (Notes & Isolation Levels)

> **Target runtimes:** SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh` on a replica set).  
> Rollback/savepoint math and CTE window function outputs were verified locally via Python 3.11 + SQLite 3.45.1.

## 1. Rollback & Savepoint Evidence (`transfer.sql`)

| Test Case | Operation | `A101` Balance | `A102` Balance | `A103` Balance | `FeeLedger` Rows | Outcome |
|-----------|-----------|----------------|----------------|----------------|------------------|---------|
| Initial Seed | Baseline | `50,000.00` | `20,000.00` | `15,000.00` (Frozen) | `0` | Ready |
| Test 1 | Valid transfer `5,000.00` (`A101 → A102`) | **`45,000.00`** | **`25,000.00`** | `15,000.00` | `0` | `COMMIT` |
| Test 2 | Transfer from Frozen `A103` | `45,000.00` | `25,000.00` | `15,000.00` | `0` | Validation `THROW` (rejected) |
| Test 3 | Deliberate crash after debiting `7,000.00` | **`45,000.00`** | **`25,000.00`** | `15,000.00` | `0` | Full `ROLLBACK` — unchanged! |
| Test 4 | Transfer `2,000.00` + failing fee (`50.00`) | **`43,000.00`** | **`27,000.00`** | `15,000.00` | **`0`** | `ROLLBACK TO FeePostingSavepoint` + `COMMIT` |

## 2. Verified Monthly Statement CTE Output (`statement_cte.sql`)

| account_id | row_num | txn_date | txn_type | amount | prev_balance | balance_after | description |
|------------|---------|----------|----------|--------|--------------|---------------|-------------|
| A101 | 1 | 2026-10-01 | Credit | 50000.00 | 0.00 | 50000.00 | Opening Balance |
| A101 | 2 | 2026-10-03 | Debit | 4000.00 | 50000.00 | 46000.00 | Rent Payment |
| A101 | 3 | 2026-10-07 | Credit | 12000.00 | 46000.00 | 58000.00 | Consulting Fee |
| A101 | 4 | 2026-10-10 | Debit | 8000.00 | 58000.00 | 50000.00 | Card Bill |
| A102 | 1 | 2026-10-01 | Credit | 20000.00 | 0.00 | 20000.00 | Opening Balance |
| A102 | 2 | 2026-10-05 | Debit | 3500.00 | 20000.00 | 16500.00 | Utilities |
| A102 | 3 | 2026-10-09 | Credit | 3500.00 | 16500.00 | 20000.00 | Reimbursement |

## 3. `READ COMMITTED` vs `SNAPSHOT` Isolation — Two-Session Timeline

In SQL Server 2025, `SNAPSHOT` isolation requires `ALTER DATABASE BankTransferDB SET ALLOW_SNAPSHOT_ISOLATION ON;` and uses row versioning in `tempdb`.

| Step | Session A (Writer: Transfer `5,000`) | Session B (`READ COMMITTED`) | Session B (`SNAPSHOT`) |
|------|--------------------------------------|------------------------------|------------------------|
| T1 | `BEGIN TRAN;` | `BEGIN TRAN;` | `SET TRANSACTION ISOLATION LEVEL SNAPSHOT; BEGIN TRAN;` |
| T2 | `UPDATE Accounts SET balance = balance - 5000 WHERE account_id = 'A101';` (holds X-lock) | `SELECT balance FROM Accounts WHERE account_id = 'A101';` → **BLOCKS** waiting for Session A's X-lock. | `SELECT balance FROM Accounts WHERE account_id = 'A101';` → **Reads `50,000.00` immediately** from `tempdb` version store (no blocking!). |
| T3 | `COMMIT;` (releases X-lock) | Unblocks and reads committed value **`45,000.00`**. | Re-running `SELECT` inside the **same** transaction still reads **`50,000.00`** (transaction-consistent snapshot). |
| T4 | — | A second `SELECT` inside the same txn sees `45,000.00` (**non-repeatable read**). | `COMMIT;` then a new transaction sees `45,000.00`. |

**Key takeaway:** `READ COMMITTED` (locking) avoids dirty reads but suffers reader-writer blocking and non-repeatable reads. `SNAPSHOT` eliminates reader-writer blocking via MVCC in `tempdb`, at the cost of extra `tempdb` version-store I/O and possible **update conflict errors (3960)** if two snapshot transactions modify the same row.

## 4. Cost & Overhead of MongoDB Multi-Document Transactions (`transaction.js`)

- **Replica-set requirement:** Requires a replica set (or sharded cluster) with oplog support; standalone instances reject `startTransaction()`.
- **WiredTiger snapshot & cache pressure:** Long-running transactions hold open older storage-engine snapshots, pinning dirty pages in cache and increasing checkpoint work.
- **Replication & write-concern latency:** `w: "majority"` waits for commit acknowledgment across a majority of voting nodes.
- **Default 60-second lifetime:** Transactions automatically abort if they exceed `transactionLifetimeLimitSeconds` (60 s default).
- **Best practice:** Keep transactions short and bounded (2–3 documents). Whenever data fits inside a single document, prefer single-document atomic operators (`$inc`, conditional updates) instead.

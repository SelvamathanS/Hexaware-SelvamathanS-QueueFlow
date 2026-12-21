# Day 5 – Set 2: Bank Branch Accounts and Customer Activity

## 1. Normalisation to 3NF / BCNF

Original columns: `(customer, address, account_number, account_type, branch, relationship_manager, balance, last_transaction_text)`

- **1NF:** Atomic cells, and replaced `last_transaction_text` with a separate `Transactions` table (one row per transaction).
- **2NF:** Split `Customers` and `Accounts` using `AccountHolders(account_id, customer_id)` so joint accounts don't duplicate customer addresses or balances.
- **3NF:** Extracted `Branches` and `RelationshipManagers` so branch info is stored only once.
- **BCNF:** If both `branch_id` and `manager_id` were in `Accounts`, `manager_id -> branch_id` would violate BCNF since `manager_id` isn't a superkey there. Keeping `branch_id` only in `RelationshipManagers` fixes this.

### Candidate & Composite Keys

| Table | Primary Key | Other Candidate Keys | Composite Key? |
| --- | --- | --- | --- |
| `Branches` | `branch_id` (IDENTITY) | `branch_code`, `ifsc_code` | No |
| `RelationshipManagers` | `manager_id` (IDENTITY) | `employee_code`, `email` | No |
| `Customers` | `customer_id` (IDENTITY) | `customer_code`, `email` | No |
| `Accounts` | `account_id` (IDENTITY) | `account_number` | No |
| `AccountHolders` | `(account_id, customer_id)` | — | **Yes** |
| `Transactions` | `txn_id` (IDENTITY) | — | No |

## 2. ER Diagram

```mermaid
erDiagram
    BRANCHES ||--o{ RELATIONSHIP_MANAGERS : "employs"
    RELATIONSHIP_MANAGERS ||--o{ ACCOUNTS : "manages"
    ACCOUNTS ||--o{ ACCOUNT_HOLDERS : "held via"
    CUSTOMERS ||--o{ ACCOUNT_HOLDERS : "owns"
    ACCOUNTS ||--o{ TRANSACTIONS : "records"

    BRANCHES {
        int branch_id PK
        varchar branch_code UK
        nvarchar branch_name
        nvarchar city
        char ifsc_code UK
    }
    RELATIONSHIP_MANAGERS {
        int manager_id PK
        varchar employee_code UK
        nvarchar full_name
        nvarchar email UK
        int branch_id FK
    }
    CUSTOMERS {
        int customer_id PK
        varchar customer_code UK
        nvarchar full_name
        nvarchar email UK
        varchar phone
        nvarchar address
        nvarchar city
    }
    ACCOUNTS {
        int account_id PK
        varchar account_number UK
        int manager_id FK
        varchar account_type
        decimal balance
        date opened_date
        varchar status
    }
    ACCOUNT_HOLDERS {
        int account_id PK, FK
        int customer_id PK, FK
        varchar holder_role
        date added_date
    }
    TRANSACTIONS {
        int txn_id PK
        int account_id FK
        varchar txn_type
        decimal amount
        nvarchar description
        datetime2 txn_timestamp
    }
```

## 3. `DROP` vs `TRUNCATE` vs `DELETE` (SQL Server 2025)

Tested on `dbo.DdlDemoLog` (`IDENTITY(1,1)`) in [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/schema.sql):

| Command | Category | Removes | Effect on `IDENTITY` | Rollback in `BEGIN TRAN` |
| --- | --- | --- | --- | --- |
| `DELETE` | DML | Selected rows (or all without `WHERE`) | Keeps counter (next row gets `4`) | Yes (rows + identity restored) |
| `TRUNCATE` | DDL | All rows (no `WHERE`) | Resets back to seed (`1`) | Yes in SQL Server |
| `DROP TABLE` | DDL | Data, schema, indexes, constraints | Table metadata deleted | Yes in SQL Server (transactional DDL) |

## 4. Why Activity Logs Fit MongoDB

- **Rolling retention:** Capped collection (`1 MB` / `500` docs) auto-drops old logs without needing cleanup jobs.
- **Fast inserts:** Append-only login/balance logs don't lock the transactional `Accounts` tables.
- **Different event fields:** Failed logins store `reason`, transfers store `amount`, ATM logins store `branch_code`, and statement events store `month` without nullable columns.
- **Recent lookups:** Index `{ customer_code: 1, event_type: 1, event_time: -1 }` makes fetching the last 5 logins fast.

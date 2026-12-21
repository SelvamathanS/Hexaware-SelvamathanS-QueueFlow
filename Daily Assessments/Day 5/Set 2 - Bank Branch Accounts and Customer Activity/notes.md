# Day 5 – Set 2: Bank Branch Accounts and Customer Activity (`notes.md`)

## 1. Normalisation to 3NF / BCNF

Original flat sheet: `(customer, address, account_number, account_type, branch, relationship_manager, balance, last_transaction_text)`

- **1NF:** Ensure each column holds atomic values and replace the free-text `last_transaction_text` with a dedicated `Transactions` table storing one row per ledger event.
- **2NF:** Separate `Customers` and `Accounts` via the junction table `AccountHolders(account_id, customer_id)` so joint accounts do not repeat customer addresses or account balances.
- **3NF:** Extract `Branches` and `RelationshipManagers` so branch metadata (`branch_name`, `city`, `ifsc_code`) is stored once.
- **BCNF:** In the naive design, putting both `branch_id` and `manager_id` inside `Accounts` introduces the functional dependency `manager_id -> branch_id` where `manager_id` is **not** a superkey of `Accounts`. Moving `branch_id` solely onto `RelationshipManagers` ensures every non-trivial determinant in every table is a candidate key.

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

## 3. `DROP` vs `TRUNCATE` vs `DELETE` Behaviour in SQL Server 2025

Observed via `dbo.DdlDemoLog` (`IDENTITY(1,1)`) in [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/schema.sql):

| Command | Category | Removes | Effect on `IDENTITY` | Rollback inside `BEGIN TRAN` |
| --- | --- | --- | --- | --- |
| `DELETE` | DML | Selected rows (or all if no `WHERE`) | **Preserves** counter (next inserted row gets `4`) | **Yes** — rows and identity restored |
| `TRUNCATE` | DDL | All rows (cannot use `WHERE`) | **Resets** counter back to seed (`1`) | **Yes** in SQL Server — rows and identity restored |
| `DROP TABLE` | DDL | All rows, schema, indexes, constraints | Table metadata is **destroyed** | **Yes** in SQL Server (transactional DDL) |

## 4. Why Customer Activity Logs Fit MongoDB Better Than SQL Server

- **Fixed-size rolling retention via capped collections:** MongoDB's capped collection automatically overwrites the oldest entries once the `size` (`1 MB`) or `max` (`500` docs) threshold is reached—no scheduled SQL `DELETE` purge jobs or table bloat.
- **High-throughput append-only writes:** Login, balance-check, and transfer telemetry are write-heavy events that benefit from fast sequential insertion without foreign-key locking against transactional `Accounts` rows.
- **Flexible per-event attributes:** A `FAILED` login stores `reason`, a `TRANSFER` stores `amount`, an `ATM` login stores `branch_code`, and a `STATEMENT` event stores `month`—no sparse nullable columns required.
- **Natural recency queries:** A compound index `{ customer_code: 1, event_type: 1, event_time: -1 }` serves "last 5 logins" in milliseconds while keeping SQL Server strictly dedicated to ACID financial balances and ledgers.

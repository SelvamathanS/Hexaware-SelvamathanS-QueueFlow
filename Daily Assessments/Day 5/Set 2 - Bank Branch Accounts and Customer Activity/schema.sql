/* ============================================================================
   Day 5 - Set 2: Bank Branch Accounts and Customer Activity
   Target Engine: Microsoft SQL Server 2025 (T-SQL)
   Script: schema.sql
   Purpose: Creates BankBranchDB in 3NF/BCNF with IDENTITY keys, UNIQUE account
            numbers, CHECK (balance >= 0 for Savings), justified cascading
            rules, and a test-table demo comparing DELETE, TRUNCATE, and DROP.
   ============================================================================ */

IF DB_ID(N'BankBranchDB') IS NULL
BEGIN
    CREATE DATABASE BankBranchDB;
END;
GO

USE BankBranchDB;
GO

DROP TABLE IF EXISTS dbo.Transactions;
DROP TABLE IF EXISTS dbo.AccountHolders;
DROP TABLE IF EXISTS dbo.Accounts;
DROP TABLE IF EXISTS dbo.RelationshipManagers;
DROP TABLE IF EXISTS dbo.Customers;
DROP TABLE IF EXISTS dbo.Branches;
DROP TABLE IF EXISTS dbo.DdlDemoLog;
GO

/* 1. Branches */
CREATE TABLE dbo.Branches (
    branch_id       INT             IDENTITY(100, 1) NOT NULL,
    branch_code     VARCHAR(15)     NOT NULL,
    branch_name     NVARCHAR(100)   NOT NULL,
    city            NVARCHAR(80)    NOT NULL,
    ifsc_code       CHAR(11)        NOT NULL,
    CONSTRAINT PK_Branches PRIMARY KEY CLUSTERED (branch_id),
    CONSTRAINT UQ_Branches_Code UNIQUE (branch_code),
    CONSTRAINT UQ_Branches_IFSC UNIQUE (ifsc_code)
);
GO

/* 2. RelationshipManagers (each RM is assigned to one home branch)
      Keeping branch_id here rather than on Accounts prevents the BCNF
      violation manager_id -> branch_id inside Accounts. */
CREATE TABLE dbo.RelationshipManagers (
    manager_id      INT             IDENTITY(1, 1) NOT NULL,
    employee_code   VARCHAR(15)     NOT NULL,
    full_name       NVARCHAR(120)   NOT NULL,
    email           NVARCHAR(150)   NOT NULL,
    branch_id       INT             NOT NULL,
    CONSTRAINT PK_RelationshipManagers PRIMARY KEY CLUSTERED (manager_id),
    CONSTRAINT UQ_RM_EmployeeCode UNIQUE (employee_code),
    CONSTRAINT UQ_RM_Email UNIQUE (email),
    /* ON DELETE NO ACTION: a branch with assigned managers cannot be deleted */
    CONSTRAINT FK_RM_Branches FOREIGN KEY (branch_id)
        REFERENCES dbo.Branches (branch_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
GO

/* 3. Customers */
CREATE TABLE dbo.Customers (
    customer_id     INT             IDENTITY(1, 1) NOT NULL,
    customer_code   VARCHAR(15)     NOT NULL,
    full_name       NVARCHAR(120)   NOT NULL,
    email           NVARCHAR(150)   NOT NULL,
    phone           VARCHAR(20)     NOT NULL,
    address         NVARCHAR(250)   NOT NULL,
    city            NVARCHAR(80)    NOT NULL,
    CONSTRAINT PK_Customers PRIMARY KEY CLUSTERED (customer_id),
    CONSTRAINT UQ_Customers_Code UNIQUE (customer_code),
    CONSTRAINT UQ_Customers_Email UNIQUE (email)
);
GO

/* 4. Accounts */
CREATE TABLE dbo.Accounts (
    account_id      INT             IDENTITY(1000, 1) NOT NULL,
    account_number  VARCHAR(20)     NOT NULL,
    manager_id      INT             NOT NULL,
    account_type    VARCHAR(20)     NOT NULL,
    balance         DECIMAL(14, 2)  NOT NULL
        CONSTRAINT DF_Accounts_Balance DEFAULT (0.00),
    opened_date     DATE            NOT NULL,
    status          VARCHAR(15)     NOT NULL
        CONSTRAINT DF_Accounts_Status DEFAULT ('Active'),
    CONSTRAINT PK_Accounts PRIMARY KEY CLUSTERED (account_id),
    CONSTRAINT UQ_Accounts_Number UNIQUE (account_number),
    CONSTRAINT CK_Accounts_Type CHECK (account_type IN ('Savings', 'Current', 'Salary', 'FixedDeposit')),
    CONSTRAINT CK_Accounts_Status CHECK (status IN ('Active', 'Dormant', 'Closed')),
    /* Savings accounts cannot be overdrawn; Current accounts may have negative OD balance */
    CONSTRAINT CK_Accounts_SavingsNonNegative CHECK (account_type <> 'Savings' OR balance >= 0.00),
    /* ON DELETE NO ACTION: regulatory retention forbids silently wiping accounts when RM changes */
    CONSTRAINT FK_Accounts_RM FOREIGN KEY (manager_id)
        REFERENCES dbo.RelationshipManagers (manager_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
GO

/* 5. AccountHolders: composite PK supports joint accounts cleanly in BCNF */
CREATE TABLE dbo.AccountHolders (
    account_id      INT             NOT NULL,
    customer_id     INT             NOT NULL,
    holder_role     VARCHAR(15)     NOT NULL
        CONSTRAINT DF_AccountHolders_Role DEFAULT ('Primary'),
    added_date      DATE            NOT NULL
        CONSTRAINT DF_AccountHolders_AddedDate DEFAULT (CAST(SYSUTCDATETIME() AS DATE)),
    CONSTRAINT PK_AccountHolders PRIMARY KEY CLUSTERED (account_id, customer_id),
    CONSTRAINT CK_AccountHolders_Role CHECK (holder_role IN ('Primary', 'Joint', 'Nominee')),
    /* ON DELETE CASCADE on account: deleting a test/closed account clears its ownership link */
    CONSTRAINT FK_AccountHolders_Accounts FOREIGN KEY (account_id)
        REFERENCES dbo.Accounts (account_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,
    /* ON DELETE NO ACTION on customer: cannot erase a customer who still owns an account */
    CONSTRAINT FK_AccountHolders_Customers FOREIGN KEY (customer_id)
        REFERENCES dbo.Customers (customer_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
GO

/* 6. Transactions: normalized replacement for the flat 'last_transaction_text' column */
CREATE TABLE dbo.Transactions (
    txn_id          INT             IDENTITY(1, 1) NOT NULL,
    account_id      INT             NOT NULL,
    txn_type        VARCHAR(10)     NOT NULL,
    amount          DECIMAL(14, 2)  NOT NULL,
    description     NVARCHAR(200)   NOT NULL,
    txn_timestamp   DATETIME2(0)    NOT NULL
        CONSTRAINT DF_Transactions_Timestamp DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_Transactions PRIMARY KEY CLUSTERED (txn_id),
    CONSTRAINT CK_Transactions_Type CHECK (txn_type IN ('Credit', 'Debit')),
    CONSTRAINT CK_Transactions_Amount CHECK (amount > 0.00),
    /* ON DELETE CASCADE: child ledger rows are tied strictly to the parent account lifecycle */
    CONSTRAINT FK_Transactions_Accounts FOREIGN KEY (account_id)
        REFERENCES dbo.Accounts (account_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION
);
GO

/* ============================================================================
   7. DELETE vs TRUNCATE vs DROP Demo on Test Table (dbo.DdlDemoLog)
   ============================================================================ */
CREATE TABLE dbo.DdlDemoLog (
    log_id      INT             IDENTITY(1, 1) NOT NULL PRIMARY KEY,
    event_note  NVARCHAR(80)    NOT NULL
);
GO

INSERT INTO dbo.DdlDemoLog (event_note) VALUES (N'Row 1'), (N'Row 2'), (N'Row 3');
SELECT 'Initial' AS phase, IDENT_CURRENT('dbo.DdlDemoLog') AS current_identity, COUNT(*) AS row_count FROM dbo.DdlDemoLog;
GO

/* 7a. DELETE inside a rolled-back transaction: rows and identity remain intact */
BEGIN TRAN;
    DELETE FROM dbo.DdlDemoLog;
    SELECT 'DELETE (before rollback)' AS phase, IDENT_CURRENT('dbo.DdlDemoLog') AS current_identity, COUNT(*) AS row_count FROM dbo.DdlDemoLog;
ROLLBACK TRAN;
SELECT 'DELETE (after rollback)' AS phase, IDENT_CURRENT('dbo.DdlDemoLog') AS current_identity, COUNT(*) AS row_count FROM dbo.DdlDemoLog;
GO

/* 7b. Committed DELETE + re-insert: identity DOES NOT reset (next value is 4) */
DELETE FROM dbo.DdlDemoLog;
INSERT INTO dbo.DdlDemoLog (event_note) VALUES (N'After committed DELETE');
SELECT 'Post-DELETE insert' AS phase, log_id, event_note FROM dbo.DdlDemoLog;
GO

/* 7c. TRUNCATE inside a rolled-back transaction: SQL Server rolls back both rows and identity */
BEGIN TRAN;
    TRUNCATE TABLE dbo.DdlDemoLog;
    SELECT 'TRUNCATE (before rollback)' AS phase, IDENT_CURRENT('dbo.DdlDemoLog') AS current_identity, COUNT(*) AS row_count FROM dbo.DdlDemoLog;
ROLLBACK TRAN;
SELECT 'TRUNCATE (after rollback)' AS phase, IDENT_CURRENT('dbo.DdlDemoLog') AS current_identity, COUNT(*) AS row_count FROM dbo.DdlDemoLog;
GO

/* 7d. Committed TRUNCATE + re-insert: identity RESETS to seed (1) */
TRUNCATE TABLE dbo.DdlDemoLog;
INSERT INTO dbo.DdlDemoLog (event_note) VALUES (N'After committed TRUNCATE');
SELECT 'Post-TRUNCATE insert' AS phase, log_id, event_note FROM dbo.DdlDemoLog;
GO

/* 7e. DROP TABLE inside a rolled-back transaction: SQL Server supports transactional DDL */
BEGIN TRAN;
    DROP TABLE dbo.DdlDemoLog;
    SELECT 'DROP (before rollback)' AS phase, OBJECT_ID('dbo.DdlDemoLog') AS table_object_id;
ROLLBACK TRAN;
SELECT 'DROP (after rollback)' AS phase, OBJECT_ID('dbo.DdlDemoLog') AS table_object_id;
GO

/* 7f. Committed DROP TABLE removes both data and table metadata permanently */
DROP TABLE dbo.DdlDemoLog;
SELECT 'Post-DROP check' AS phase, OBJECT_ID('dbo.DdlDemoLog') AS table_object_id;
GO

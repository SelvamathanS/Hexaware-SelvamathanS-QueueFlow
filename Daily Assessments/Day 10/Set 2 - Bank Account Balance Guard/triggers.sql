-- Day 10 Set 2: Bank account balance guard and transaction audit triggers (Day10BankBalanceGuardDB)

IF DB_ID(N'Day10BankBalanceGuardDB') IS NULL
    CREATE DATABASE Day10BankBalanceGuardDB;
GO

USE Day10BankBalanceGuardDB;
GO

DROP VIEW IF EXISTS dbo.vw_accounts_edit;
DROP TABLE IF EXISTS dbo.transaction_audit;
DROP TABLE IF EXISTS dbo.account_transaction;
DROP TABLE IF EXISTS dbo.accounts;
DROP TABLE IF EXISTS dbo.recursive_demo;
GO

CREATE TABLE dbo.accounts (
    account_id   INT PRIMARY KEY,
    holder_name  NVARCHAR(100) NOT NULL,
    account_type VARCHAR(20) NOT NULL CHECK (account_type IN ('Savings', 'Current')),
    balance      DECIMAL(14,2) NOT NULL
);

CREATE TABLE dbo.account_transaction (
    txn_id     INT IDENTITY(1,1) PRIMARY KEY,
    account_id INT NOT NULL REFERENCES dbo.accounts(account_id),
    txn_type   VARCHAR(10) NOT NULL CHECK (txn_type IN ('DEPOSIT', 'WITHDRAW')),
    amount     DECIMAL(14,2) NOT NULL CHECK (amount > 0),
    note       NVARCHAR(120) NULL,
    txn_at     DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.transaction_audit (
    audit_id    INT IDENTITY(1,1) PRIMARY KEY,
    action_type VARCHAR(10) NOT NULL,
    txn_id      INT NOT NULL,
    account_id  INT NOT NULL,
    old_amount  DECIMAL(14,2) NULL,
    new_amount  DECIMAL(14,2) NULL,
    old_type    VARCHAR(10) NULL,
    new_type    VARCHAR(10) NULL,
    changed_by  NVARCHAR(128) NOT NULL,
    changed_at  DATETIME2(3) NOT NULL
);

CREATE TABLE dbo.recursive_demo (
    demo_id   INT PRIMARY KEY,
    counter   INT NOT NULL,
    last_note NVARCHAR(100) NULL
);
GO

INSERT INTO dbo.accounts (account_id, holder_name, account_type, balance)
VALUES
    (101, N'Asha Nair',   'Savings', 5000.00),
    (102, N'Vikram Rao',  'Savings', 1200.00),
    (103, N'Meera Iyer',  'Current', 3000.00),
    (104, N'Rohan Das',   'Savings',  800.00),
    (105, N'Priya Menon', 'Current',  400.00);

INSERT INTO dbo.recursive_demo (demo_id, counter, last_note)
VALUES (1, 0, N'Seeded');
GO

-- Logs INSERT, UPDATE, and DELETE operations on account_transaction using inserted/deleted.
CREATE OR ALTER TRIGGER dbo.trg_account_txn_audit
ON dbo.account_transaction
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.transaction_audit
            (action_type, txn_id, account_id, old_amount, new_amount, old_type, new_type, changed_by, changed_at)
        SELECT
            'UPDATE', i.txn_id, i.account_id, d.amount, i.amount, d.txn_type, i.txn_type, ORIGINAL_LOGIN(), SYSDATETIME()
        FROM inserted AS i
        INNER JOIN deleted AS d ON d.txn_id = i.txn_id;
    END
    ELSE IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.transaction_audit
            (action_type, txn_id, account_id, old_amount, new_amount, old_type, new_type, changed_by, changed_at)
        SELECT
            'INSERT', i.txn_id, i.account_id, NULL, i.amount, NULL, i.txn_type, ORIGINAL_LOGIN(), SYSDATETIME()
        FROM inserted AS i;
    END
    ELSE IF EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.transaction_audit
            (action_type, txn_id, account_id, old_amount, new_amount, old_type, new_type, changed_by, changed_at)
        SELECT
            'DELETE', d.txn_id, d.account_id, d.amount, NULL, d.txn_type, NULL, ORIGINAL_LOGIN(), SYSDATETIME()
        FROM deleted AS d;
    END
END;
GO

CREATE OR ALTER VIEW dbo.vw_accounts_edit
AS
SELECT
    account_id,
    holder_name,
    account_type,
    balance
FROM dbo.accounts;
GO

-- Blocks any update that pushes a Savings account below 0; rolls back the entire batch.
CREATE OR ALTER TRIGGER dbo.trg_vw_accounts_guard
ON dbo.vw_accounts_edit
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted)
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE i.account_type = 'Savings'
          AND i.balance < 0
    )
    BEGIN
        THROW 51001, 'Savings account balance cannot go below 0. Entire batch rejected.', 1;
    END;

    UPDATE a
    SET
        a.holder_name = i.holder_name,
        a.account_type = i.account_type,
        a.balance = i.balance
    FROM dbo.accounts AS a
    INNER JOIN inserted AS i ON i.account_id = a.account_id;
END;
GO

-- Prevents self-update loop from reaching SQL Server's 32-level nesting limit.
CREATE OR ALTER TRIGGER dbo.trg_recursive_demo
ON dbo.recursive_demo
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF TRIGGER_NESTLEVEL() > 1
        RETURN;

    UPDATE r
    SET
        r.counter = r.counter + 1,
        r.last_note = CONCAT('Stopped cleanly at nest level ', TRIGGER_NESTLEVEL())
    FROM dbo.recursive_demo AS r
    INNER JOIN inserted AS i ON i.demo_id = r.demo_id;
END;
GO

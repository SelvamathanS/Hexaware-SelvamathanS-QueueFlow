/* ============================================================================
   Day 8 - Set 1: Bank Funds Transfer (SQL Server 2025 / T-SQL)
   File: transfer.sql
   Demonstrates:
     - BEGIN TRAN / COMMIT / ROLLBACK with TRY...CATCH, THROW, SET XACT_ABORT ON
     - Balance and account status validation before debit
     - Deliberate failure after debit showing full rollback leaves balances unchanged
     - SAVEPOINT (SAVE TRANSACTION) rolling back only fee posting while keeping transfer
   ============================================================================ */

IF DB_ID(N'BankTransferDB') IS NULL
    CREATE DATABASE BankTransferDB;
GO

USE BankTransferDB;
GO

/* ----------------------------- DDL (Reset) -------------------------------- */
IF OBJECT_ID(N'dbo.usp_TransferFunds',   N'P') IS NOT NULL DROP PROCEDURE dbo.usp_TransferFunds;
IF OBJECT_ID(N'dbo.FeeLedger',           N'U') IS NOT NULL DROP TABLE dbo.FeeLedger;
IF OBJECT_ID(N'dbo.AccountTransactions', N'U') IS NOT NULL DROP TABLE dbo.AccountTransactions;
IF OBJECT_ID(N'dbo.Accounts',            N'U') IS NOT NULL DROP TABLE dbo.Accounts;
GO

CREATE TABLE dbo.Accounts (
    account_id   VARCHAR(10)   NOT NULL PRIMARY KEY,
    holder_name  VARCHAR(60)   NOT NULL,
    account_type VARCHAR(20)   NOT NULL,
    balance      DECIMAL(14,2) NOT NULL CHECK (balance >= 0),
    status       VARCHAR(15)   NOT NULL CHECK (status IN ('Active', 'Frozen', 'Closed'))
);

CREATE TABLE dbo.AccountTransactions (
    txn_id        INT           NOT NULL IDENTITY(1,1) PRIMARY KEY,
    account_id    VARCHAR(10)   NOT NULL FOREIGN KEY REFERENCES dbo.Accounts(account_id),
    txn_date      DATE          NOT NULL,
    txn_type      VARCHAR(10)   NOT NULL CHECK (txn_type IN ('Debit', 'Credit')),
    amount        DECIMAL(14,2) NOT NULL,
    balance_after DECIMAL(14,2) NOT NULL,
    description   VARCHAR(100)  NOT NULL
);

CREATE TABLE dbo.FeeLedger (
    fee_id     INT           NOT NULL IDENTITY(1,1) PRIMARY KEY,
    txn_ref    VARCHAR(30)   NOT NULL,
    account_id VARCHAR(10)   NOT NULL FOREIGN KEY REFERENCES dbo.Accounts(account_id),
    fee_amount DECIMAL(10,2) NOT NULL CHECK (fee_amount > 0),
    fee_status VARCHAR(20)   NOT NULL,
    posted_at  DATETIME2     NOT NULL DEFAULT SYSDATETIME()
);
GO

/* ------------------------------ Seed Data --------------------------------- */
INSERT INTO dbo.Accounts (account_id, holder_name, account_type, balance, status) VALUES
    ('A101', 'Arun Kumar',       'Savings', 50000.00, 'Active'),
    ('A102', 'Meera Devi',       'Savings', 20000.00, 'Active'),
    ('A103', 'Frozen Corp',      'Current', 15000.00, 'Frozen'),
    ('A104', 'Low Balance User', 'Savings',   500.00, 'Active');
GO

/* ---------------------- Stored Procedure: Transfer ------------------------ */
CREATE PROCEDURE dbo.usp_TransferFunds
    @FromAccount        VARCHAR(10),
    @ToAccount          VARCHAR(10),
    @Amount             DECIMAL(14,2),
    @SimulatePostDebit  BIT = 0,          -- 1 = deliberate failure after debit
    @FeeAmount          DECIMAL(10,2) = 0,-- >0 attempts fee posting under SAVEPOINT
    @SimulateFeeError   BIT = 0           -- 1 = rollback ONLY fee step
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @FromBalance DECIMAL(14,2),
            @FromStatus  VARCHAR(15),
            @ToBalance   DECIMAL(14,2),
            @ToStatus    VARCHAR(15);

    IF @Amount <= 0
        THROW 50001, 'Transfer amount must be greater than zero.', 1;

    IF @FromAccount = @ToAccount
        THROW 50002, 'Source and destination accounts must differ.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Lock source & destination rows inside the transaction (deterministic order)
        SELECT @FromBalance = balance, @FromStatus = status
        FROM dbo.Accounts WITH (UPDLOCK, ROWLOCK)
        WHERE account_id = @FromAccount;

        SELECT @ToBalance = balance, @ToStatus = status
        FROM dbo.Accounts WITH (UPDLOCK, ROWLOCK)
        WHERE account_id = @ToAccount;

        IF @FromStatus IS NULL
            THROW 50003, 'Source account does not exist.', 1;

        IF @ToStatus IS NULL
            THROW 50004, 'Destination account does not exist.', 1;

        IF @FromStatus <> 'Active'
            THROW 50005, 'Source account is not Active.', 1;

        IF @ToStatus <> 'Active'
            THROW 50006, 'Destination account is not Active.', 1;

        IF @FromBalance < @Amount
            THROW 50007, 'Insufficient funds in source account.', 1;

        -- Step 1: Debit source
        UPDATE dbo.Accounts
        SET balance = balance - @Amount
        WHERE account_id = @FromAccount;

        -- Deliberate failure after debit (Task 2)
        IF @SimulatePostDebit = 1
            THROW 50099, 'Simulated system failure immediately after debit!', 1;

        -- Step 2: Credit destination
        UPDATE dbo.Accounts
        SET balance = balance + @Amount
        WHERE account_id = @ToAccount;

        -- Audit ledger entries
        INSERT INTO dbo.AccountTransactions (account_id, txn_date, txn_type, amount, balance_after, description)
        VALUES
            (@FromAccount, CAST(GETDATE() AS DATE), 'Debit',  @Amount, @FromBalance - @Amount, 'Transfer to ' + @ToAccount),
            (@ToAccount,   CAST(GETDATE() AS DATE), 'Credit', @Amount, @ToBalance + @Amount,   'Transfer from ' + @FromAccount);

        -- Step 3: Optional fee posting protected by a SAVEPOINT (Task 3)
        IF @FeeAmount > 0
        BEGIN
            SAVE TRANSACTION FeePostingSavepoint;

            BEGIN TRY
                INSERT INTO dbo.FeeLedger (txn_ref, account_id, fee_amount, fee_status)
                VALUES ('TXN-' + CONVERT(VARCHAR(12), CAST(@Amount AS INT)), @FromAccount, @FeeAmount, 'Pending');

                IF @SimulateFeeError = 1
                    THROW 50088, 'Simulated fee-service failure; rolling back fee step only.', 1;
            END TRY
            BEGIN CATCH
                -- Roll back ONLY back to the savepoint; keep debit + credit intact
                IF @@TRANCOUNT > 0
                    ROLLBACK TRANSACTION FeePostingSavepoint;

                PRINT 'Fee posting failed and was rolled back to savepoint. Transfer retained. Reason: ' + ERROR_MESSAGE();
            END CATCH
        END

        COMMIT TRANSACTION;
        PRINT 'Transfer committed successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

/* ============================================================================
   DEMONSTRATION RUNS & VERIFICATION CHECKPOINTS
   ============================================================================ */

-- Initial state
SELECT account_id, balance, status FROM dbo.Accounts ORDER BY account_id;

-- Test 1: Valid transfer A101 -> A102 (5,000.00)
EXEC dbo.usp_TransferFunds @FromAccount = 'A101', @ToAccount = 'A102', @Amount = 5000.00;
SELECT account_id, balance, status FROM dbo.Accounts ORDER BY account_id;
-- Expected: A101 = 45000.00, A102 = 25000.00

-- Test 2: Validation error (Frozen account A103)
BEGIN TRY
    EXEC dbo.usp_TransferFunds @FromAccount = 'A103', @ToAccount = 'A102', @Amount = 1000.00;
END TRY
BEGIN CATCH
    PRINT 'Test 2 caught expected error: ' + ERROR_MESSAGE();
END CATCH;

-- Test 3: Deliberate failure AFTER debit -> FULL ROLLBACK (Task 2)
BEGIN TRY
    EXEC dbo.usp_TransferFunds @FromAccount = 'A101', @ToAccount = 'A102', @Amount = 7000.00, @SimulatePostDebit = 1;
END TRY
BEGIN CATCH
    PRINT 'Test 3 caught expected crash: ' + ERROR_MESSAGE();
END CATCH;
SELECT account_id, balance, status FROM dbo.Accounts ORDER BY account_id;
-- Expected: UNCHANGED (A101 = 45000.00, A102 = 25000.00)

-- Test 4: SAVEPOINT rollback of fee step while retaining transfer A101 -> A102 (2,000.00) (Task 3)
EXEC dbo.usp_TransferFunds
    @FromAccount      = 'A101',
    @ToAccount        = 'A102',
    @Amount           = 2000.00,
    @FeeAmount        = 50.00,
    @SimulateFeeError = 1;

SELECT account_id, balance, status FROM dbo.Accounts ORDER BY account_id;
-- Expected: A101 = 43000.00, A102 = 27000.00 (transfer KEPT)
SELECT * FROM dbo.FeeLedger;
-- Expected: 0 rows (fee posting ROLLED BACK to FeePostingSavepoint)
GO

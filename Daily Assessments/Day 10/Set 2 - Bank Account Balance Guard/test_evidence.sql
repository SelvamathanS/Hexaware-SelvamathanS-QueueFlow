-- Day 10 Set 2: Test evidence for bank balance guard and audit triggers

USE Day10BankBalanceGuardDB;
GO

-- 1. INSERT, UPDATE, and DELETE on account_transaction
INSERT INTO dbo.account_transaction (account_id, txn_type, amount, note)
VALUES (101, 'DEPOSIT', 1500.00, N'Salary credit');

DECLARE @txn_id INT = SCOPE_IDENTITY();

UPDATE dbo.account_transaction
SET amount = 1750.00, note = N'Salary adjustment'
WHERE txn_id = @txn_id;

DELETE FROM dbo.account_transaction
WHERE txn_id = @txn_id;

SELECT * FROM dbo.transaction_audit ORDER BY audit_id;
GO

-- 2. Batch update of 5 accounts via vw_accounts_edit: account 104 (Savings, 800) goes to -200
SELECT 'BEFORE BATCH' AS stage, * FROM dbo.accounts ORDER BY account_id;

BEGIN TRY
    UPDATE dbo.vw_accounts_edit
    SET balance = balance - 1000.00
    WHERE account_id IN (101, 102, 103, 104, 105);
END TRY
BEGIN CATCH
    DECLARE @err_num INT = ERROR_NUMBER(), @err_msg NVARCHAR(4000) = ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT @err_num AS error_number, @err_msg AS error_message;
END CATCH;

SELECT 'AFTER BATCH (UNCHANGED)' AS stage, * FROM dbo.accounts ORDER BY account_id;
GO

-- 3. Nested/recursive trigger prevention demo with RECURSIVE_TRIGGERS temporarily ON
ALTER DATABASE Day10BankBalanceGuardDB SET RECURSIVE_TRIGGERS ON;
GO

UPDATE dbo.recursive_demo
SET last_note = N'External update'
WHERE demo_id = 1;

SELECT * FROM dbo.recursive_demo;
GO

ALTER DATABASE Day10BankBalanceGuardDB SET RECURSIVE_TRIGGERS OFF;
GO

-- Note: server-wide nested triggers can also be disabled by a DBA with:
--   EXEC sp_configure 'nested triggers', 0; RECONFIGURE;

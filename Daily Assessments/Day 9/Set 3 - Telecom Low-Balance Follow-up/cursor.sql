-- Day 9 Set 3: Cursor vs set-based low-balance notification benchmark

USE Day9TelecomBalanceDB;
GO

SET NOCOUNT ON;

-- 1. Cursor approach (row-by-row inserts)
DELETE FROM dbo.notifications WHERE source_method = 'Cursor';

DECLARE @CursorStart DATETIME2 = SYSDATETIME();
DECLARE @SubId INT;
DECLARE @Bal DECIMAL(10,2);
DECLARE @Msg NVARCHAR(200);

DECLARE low_bal_cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT subscriber_id, balance
    FROM dbo.subscribers
    WHERE account_type = 'Prepaid'
      AND balance < 50.00
    ORDER BY subscriber_id;

OPEN low_bal_cur;
FETCH NEXT FROM low_bal_cur INTO @SubId, @Bal;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @Msg = N'Low balance alert: Rs. ' + CAST(@Bal AS NVARCHAR(20)) + N' remaining. Please recharge soon.';

    INSERT INTO dbo.notifications (subscriber_id, message, source_method)
    VALUES (@SubId, @Msg, 'Cursor');

    FETCH NEXT FROM low_bal_cur INTO @SubId, @Bal;
END;

CLOSE low_bal_cur;
DEALLOCATE low_bal_cur;

DECLARE @CursorEnd DATETIME2 = SYSDATETIME();
DECLARE @CursorMs INT = DATEDIFF(MILLISECOND, @CursorStart, @CursorEnd);
DECLARE @CursorRows INT = (SELECT COUNT(*) FROM dbo.notifications WHERE source_method = 'Cursor');

-- 2. Set-based approach (single INSERT...SELECT)
DELETE FROM dbo.notifications WHERE source_method = 'SetBased';

DECLARE @SetStart DATETIME2 = SYSDATETIME();

INSERT INTO dbo.notifications (subscriber_id, message, source_method)
SELECT
    subscriber_id,
    N'Low balance alert: Rs. ' + CAST(balance AS NVARCHAR(20)) + N' remaining. Please recharge soon.',
    'SetBased'
FROM dbo.subscribers
WHERE account_type = 'Prepaid'
  AND balance < 50.00;

DECLARE @SetEnd DATETIME2 = SYSDATETIME();
DECLARE @SetMs INT = DATEDIFF(MILLISECOND, @SetStart, @SetEnd);
DECLARE @SetRows INT = (SELECT COUNT(*) FROM dbo.notifications WHERE source_method = 'SetBased');

PRINT 'Cursor   -> rows: ' + CAST(@CursorRows AS VARCHAR(12)) + ', elapsed: ' + CAST(@CursorMs AS VARCHAR(12)) + ' ms';
PRINT 'SetBased -> rows: ' + CAST(@SetRows AS VARCHAR(12)) + ', elapsed: ' + CAST(@SetMs AS VARCHAR(12)) + ' ms';

SELECT 'Cursor'   AS method, @CursorRows AS rows_inserted, @CursorMs AS elapsed_ms
UNION ALL
SELECT 'SetBased' AS method, @SetRows    AS rows_inserted, @SetMs    AS elapsed_ms;
GO

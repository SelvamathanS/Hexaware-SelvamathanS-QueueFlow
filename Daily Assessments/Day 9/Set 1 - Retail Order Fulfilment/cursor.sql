-- Day 9 Set 1: Cursor vs set-based follow-up flagging for stale pending orders

USE Day9RetailFulfilmentDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_FlagPendingOrders_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.follow_ups WHERE source_method = 'Cursor';

    DECLARE @OrderId INT;
    DECLARE @DaysPending INT;
    DECLARE @Reason NVARCHAR(200);

    DECLARE pending_cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT
            order_id,
            DATEDIFF(DAY, order_date, CAST(GETDATE() AS DATE))
        FROM dbo.orders
        WHERE status = 'Pending'
          AND DATEDIFF(DAY, order_date, CAST(GETDATE() AS DATE)) > 3
        ORDER BY order_id;

    OPEN pending_cur;
    FETCH NEXT FROM pending_cur INTO @OrderId, @DaysPending;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @Reason = N'Pending for ' + CAST(@DaysPending AS NVARCHAR(10)) + N' days - follow up with warehouse';

        INSERT INTO dbo.follow_ups (order_id, reason, source_method)
        VALUES (@OrderId, @Reason, 'Cursor');

        FETCH NEXT FROM pending_cur INTO @OrderId, @DaysPending;
    END;

    CLOSE pending_cur;
    DEALLOCATE pending_cur;
END;
GO

-- Run cursor approach
PRINT '--- Cursor approach ---';
EXEC dbo.usp_FlagPendingOrders_Cursor;

-- Equivalent single set-based INSERT...SELECT tagged separately for comparison
PRINT '--- Set-based approach ---';
DELETE FROM dbo.follow_ups WHERE source_method = 'SetBased';

INSERT INTO dbo.follow_ups (order_id, reason, source_method)
SELECT
    order_id,
    N'Pending for ' + CAST(DATEDIFF(DAY, order_date, CAST(GETDATE() AS DATE)) AS NVARCHAR(10))
        + N' days - follow up with warehouse',
    'SetBased'
FROM dbo.orders
WHERE status = 'Pending'
  AND DATEDIFF(DAY, order_date, CAST(GETDATE() AS DATE)) > 3;

SELECT source_method, COUNT(*) AS flagged_count
FROM dbo.follow_ups
GROUP BY source_method
ORDER BY source_method;

SELECT follow_up_id, order_id, reason, source_method
FROM dbo.follow_ups
ORDER BY source_method, order_id;
GO

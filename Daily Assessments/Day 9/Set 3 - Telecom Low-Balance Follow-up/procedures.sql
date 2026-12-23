-- Day 9 Set 3: Transactional recharge procedure and helper functions

USE Day9TelecomBalanceDB;
GO

-- Scalar function returning remaining validity days (0 if already expired).
CREATE OR ALTER FUNCTION dbo.fn_ValidityDaysLeft (@SubscriberId INT)
RETURNS INT
AS
BEGIN
    DECLARE @EndDate DATE;

    SELECT @EndDate = validity_end_date
    FROM dbo.subscribers
    WHERE subscriber_id = @SubscriberId;

    IF @EndDate IS NULL
        RETURN NULL;

    DECLARE @DaysLeft INT = DATEDIFF(DAY, CAST(GETDATE() AS DATE), @EndDate);
    RETURN CASE WHEN @DaysLeft < 0 THEN 0 ELSE @DaysLeft END;
END;
GO

-- Inline TVF returning the 5 most recent recharges for a subscriber.
CREATE OR ALTER FUNCTION dbo.fn_LastFiveRecharges (@SubscriberId INT)
RETURNS TABLE
AS
RETURN (
    SELECT TOP (5)
        r.recharge_id,
        r.plan_id,
        p.plan_name,
        r.amount,
        r.channel,
        r.recharged_at
    FROM dbo.recharge_history r
    JOIN dbo.plans p ON p.plan_id = r.plan_id
    WHERE r.subscriber_id = @SubscriberId
    ORDER BY r.recharged_at DESC, r.recharge_id DESC
);
GO

CREATE OR ALTER PROCEDURE dbo.usp_Recharge
    @SubscriberId INT,
    @Amount       DECIMAL(10,2),
    @Channel      VARCHAR(30) = 'App',
    @NewBalance   DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @NewBalance = NULL;

    IF @Amount IS NULL OR @Amount <= 0
        THROW 52001, 'Recharge amount must be greater than zero.', 1;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @PlanId INT;
        DECLARE @IsActive BIT;
        DECLARE @CurrentBalance DECIMAL(10,2);

        SELECT
            @PlanId         = s.plan_id,
            @IsActive       = p.is_active,
            @CurrentBalance = s.balance
        FROM dbo.subscribers s WITH (UPDLOCK, ROWLOCK)
        JOIN dbo.plans p ON p.plan_id = s.plan_id
        WHERE s.subscriber_id = @SubscriberId;

        IF @PlanId IS NULL
            THROW 52002, 'Subscriber not found.', 1;

        IF @IsActive = 0
            THROW 52003, 'Recharge blocked: subscriber plan is inactive.', 1;

        UPDATE dbo.subscribers
        SET balance = balance + @Amount
        WHERE subscriber_id = @SubscriberId;

        INSERT INTO dbo.recharge_history (subscriber_id, plan_id, amount, channel)
        VALUES (@SubscriberId, @PlanId, @Amount, @Channel);

        SET @NewBalance = @CurrentBalance + @Amount;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        SET @NewBalance = NULL;
        THROW;
    END CATCH;
END;
GO

-- Test 1: Valid recharge on subscriber 1
PRINT '--- Valid recharge test (subscriber_id = 1) ---';
DECLARE @Bal DECIMAL(10,2);
EXEC dbo.usp_Recharge
    @SubscriberId = 1,
    @Amount       = 199.00,
    @Channel      = 'UPI',
    @NewBalance   = @Bal OUTPUT;

SELECT
    1 AS subscriber_id,
    @Bal AS new_balance,
    dbo.fn_ValidityDaysLeft(1) AS validity_days_left;

-- Test 2: Invalid recharge amount (<= 0)
PRINT '--- Invalid amount failure test ---';
BEGIN TRY
    EXEC dbo.usp_Recharge
        @SubscriberId = 1,
        @Amount       = -50.00,
        @Channel      = 'App',
        @NewBalance   = @Bal OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'Expected invalid-amount error: ' + ERROR_MESSAGE();
END CATCH;

-- Test 3: Inactive plan (subscriber_id = 10 on Legacy 99 plan)
PRINT '--- Inactive plan failure test (subscriber_id = 10) ---';
BEGIN TRY
    EXEC dbo.usp_Recharge
        @SubscriberId = 10,
        @Amount       = 99.00,
        @Channel      = 'App',
        @NewBalance   = @Bal OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'Expected inactive-plan error: ' + ERROR_MESSAGE();
END CATCH;

PRINT '--- Scalar fn_ValidityDaysLeft ---';
SELECT
    subscriber_id,
    mobile_number,
    balance,
    validity_end_date,
    dbo.fn_ValidityDaysLeft(subscriber_id) AS days_left
FROM dbo.subscribers
WHERE subscriber_id IN (1, 2, 10)
ORDER BY subscriber_id;

PRINT '--- Inline TVF fn_LastFiveRecharges(1) ---';
SELECT * FROM dbo.fn_LastFiveRecharges(1);
GO

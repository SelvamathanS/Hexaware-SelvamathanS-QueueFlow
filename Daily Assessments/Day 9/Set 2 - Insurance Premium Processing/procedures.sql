-- Day 9 Set 2: Policy renewal procedure, NCB scalar function, and agent quote TVF

USE Day9InsuranceRenewalDB;
GO

-- Scalar function applying No-Claim Bonus (NCB) discount:
-- 0% if any Approved/Settled claim exists, otherwise 20% (3+ yrs) or 10% (1-2 yrs).
CREATE OR ALTER FUNCTION dbo.fn_PremiumWithNoClaimDiscount (@PolicyId INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @BasePremium DECIMAL(10,2);
    DECLARE @ClaimFreeYears INT;
    DECLARE @HasValidClaim BIT = 0;
    DECLARE @DiscountRate DECIMAL(4,2) = 0.00;

    SELECT
        @BasePremium    = annual_premium,
        @ClaimFreeYears = claim_free_years
    FROM dbo.policies
    WHERE policy_id = @PolicyId;

    IF @BasePremium IS NULL
        RETURN NULL;

    IF EXISTS (
        SELECT 1
        FROM dbo.claims
        WHERE policy_id = @PolicyId
          AND status IN ('Approved', 'Settled')
    )
        SET @HasValidClaim = 1;

    IF @HasValidClaim = 0
    BEGIN
        SET @DiscountRate = CASE
            WHEN @ClaimFreeYears >= 3 THEN 0.20
            WHEN @ClaimFreeYears >= 1 THEN 0.10
            ELSE 0.00
        END;
    END;

    RETURN CAST(ROUND(@BasePremium * (1.00 - @DiscountRate), 2) AS DECIMAL(10,2));
END;
GO

-- Inline TVF listing upcoming active renewal quotes assigned to an agent.
CREATE OR ALTER FUNCTION dbo.fn_AgentRenewalQuotes (@AgentId INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        p.policy_id,
        p.policy_number,
        c.full_name AS customer_name,
        p.policy_type,
        p.annual_premium AS base_premium,
        dbo.fn_PremiumWithNoClaimDiscount(p.policy_id) AS renewal_quote,
        p.expiry_date,
        DATEDIFF(DAY, CAST(GETDATE() AS DATE), p.expiry_date) AS days_until_due
    FROM dbo.policies p
    JOIN dbo.customers c ON c.customer_id = p.customer_id
    WHERE p.agent_id = @AgentId
      AND p.status = 'Active'
      AND p.expiry_date BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, 60, CAST(GETDATE() AS DATE))
);
GO

CREATE OR ALTER PROCEDURE dbo.usp_RenewPolicy
    @PolicyId       INT,
    @RenewMonths    INT = 12,
    @NewExpiryDate  DATE OUTPUT,
    @RenewedPremium DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @NewExpiryDate = NULL;
    SET @RenewedPremium = NULL;

    IF @RenewMonths IS NULL OR @RenewMonths <= 0
        THROW 51001, 'Renewal duration in months must be greater than zero.', 1;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @Status VARCHAR(20);
        DECLARE @CurrentExpiry DATE;
        DECLARE @CurrentPremium DECIMAL(10,2);

        SELECT
            @Status         = status,
            @CurrentExpiry  = expiry_date,
            @CurrentPremium = annual_premium
        FROM dbo.policies WITH (UPDLOCK, ROWLOCK)
        WHERE policy_id = @PolicyId;

        IF @Status IS NULL
            THROW 51002, 'Policy not found.', 1;

        IF @Status <> 'Active'
            THROW 51003, 'Only Active policies can be renewed.', 1;

        IF EXISTS (
            SELECT 1
            FROM dbo.claims
            WHERE policy_id = @PolicyId
              AND status = 'Pending'
        )
            THROW 51004, 'Renewal blocked: policy has a pending claim.', 1;

        SET @RenewedPremium = dbo.fn_PremiumWithNoClaimDiscount(@PolicyId);
        SET @NewExpiryDate  = DATEADD(MONTH, @RenewMonths, @CurrentExpiry);

        UPDATE dbo.policies
        SET
            expiry_date    = @NewExpiryDate,
            annual_premium = @RenewedPremium
        WHERE policy_id = @PolicyId;

        INSERT INTO dbo.renewal_audit
            (policy_id, old_expiry_date, new_expiry_date, old_premium, renewed_premium, notes)
        VALUES
            (@PolicyId, @CurrentExpiry, @NewExpiryDate, @CurrentPremium, @RenewedPremium,
             N'Renewed for ' + CAST(@RenewMonths AS NVARCHAR(10)) + N' months');

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        SET @NewExpiryDate = NULL;
        SET @RenewedPremium = NULL;
        THROW;
    END CATCH;
END;
GO

-- Test 1: Valid renewal (POL-2026-001: Active, 3 claim-free years -> 20% NCB)
PRINT '--- Valid renewal test (policy_id = 1) ---';
DECLARE @NewExp DATE, @NewPrem DECIMAL(10,2);
EXEC dbo.usp_RenewPolicy
    @PolicyId       = 1,
    @RenewMonths    = 12,
    @NewExpiryDate  = @NewExp OUTPUT,
    @RenewedPremium = @NewPrem OUTPUT;

SELECT 1 AS policy_id, @NewExp AS new_expiry_date, @NewPrem AS renewed_premium;

-- Test 2: Lapsed policy failure (POL-2026-006)
PRINT '--- Lapsed policy failure test (policy_id = 6) ---';
BEGIN TRY
    EXEC dbo.usp_RenewPolicy
        @PolicyId       = 6,
        @RenewMonths    = 12,
        @NewExpiryDate  = @NewExp OUTPUT,
        @RenewedPremium = @NewPrem OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'Expected lapsed-policy error: ' + ERROR_MESSAGE();
END CATCH;

-- Test 3: Pending claim failure (POL-2026-002)
PRINT '--- Pending claim failure test (policy_id = 2) ---';
BEGIN TRY
    EXEC dbo.usp_RenewPolicy
        @PolicyId       = 2,
        @RenewMonths    = 12,
        @NewExpiryDate  = @NewExp OUTPUT,
        @RenewedPremium = @NewPrem OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'Expected pending-claim error: ' + ERROR_MESSAGE();
END CATCH;

PRINT '--- renewal_audit ---';
SELECT * FROM dbo.renewal_audit ORDER BY audit_id;

PRINT '--- Scalar fn_PremiumWithNoClaimDiscount ---';
SELECT
    policy_id,
    policy_number,
    annual_premium,
    claim_free_years,
    dbo.fn_PremiumWithNoClaimDiscount(policy_id) AS ncb_premium
FROM dbo.policies
WHERE policy_id IN (2, 3, 4, 10)
ORDER BY policy_id;

PRINT '--- Inline TVF fn_AgentRenewalQuotes(1) ---';
SELECT * FROM dbo.fn_AgentRenewalQuotes(1) ORDER BY days_until_due;
GO

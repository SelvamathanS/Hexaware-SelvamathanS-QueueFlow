-- Day 9 Set 3: Telecom low-balance schema, bulk seed data, and views

IF DB_ID(N'Day9TelecomBalanceDB') IS NULL
    CREATE DATABASE Day9TelecomBalanceDB;
GO

USE Day9TelecomBalanceDB;
GO

DROP VIEW IF EXISTS dbo.vw_recharge_summary;
DROP VIEW IF EXISTS dbo.vw_prepaid_subscribers;
DROP TABLE IF EXISTS dbo.notifications;
DROP TABLE IF EXISTS dbo.recharge_history;
DROP TABLE IF EXISTS dbo.subscribers;
DROP TABLE IF EXISTS dbo.plans;
GO

CREATE TABLE dbo.plans (
    plan_id        INT IDENTITY(1,1) PRIMARY KEY,
    plan_name      NVARCHAR(80)  NOT NULL,
    plan_type      VARCHAR(10)   NOT NULL CHECK (plan_type IN ('Prepaid', 'Postpaid')),
    monthly_charge DECIMAL(10,2) NOT NULL CHECK (monthly_charge >= 0),
    validity_days  INT NOT NULL CHECK (validity_days > 0),
    is_active      BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.subscribers (
    subscriber_id     INT IDENTITY(1,1) PRIMARY KEY,
    mobile_number     VARCHAR(15)   NOT NULL UNIQUE,
    full_name         NVARCHAR(100) NOT NULL,
    plan_id           INT NOT NULL REFERENCES dbo.plans(plan_id),
    account_type      VARCHAR(10)   NOT NULL CHECK (account_type IN ('Prepaid', 'Postpaid')),
    balance           DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    validity_end_date DATE NOT NULL,
    status            VARCHAR(20)   NOT NULL CHECK (status IN ('Active', 'Suspended'))
);

CREATE TABLE dbo.recharge_history (
    recharge_id   INT IDENTITY(1,1) PRIMARY KEY,
    subscriber_id INT NOT NULL REFERENCES dbo.subscribers(subscriber_id),
    plan_id       INT NOT NULL REFERENCES dbo.plans(plan_id),
    amount        DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    recharged_at  DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    channel       VARCHAR(30) NOT NULL DEFAULT 'App'
);

CREATE TABLE dbo.notifications (
    notification_id INT IDENTITY(1,1) PRIMARY KEY,
    subscriber_id   INT NOT NULL REFERENCES dbo.subscribers(subscriber_id),
    message         NVARCHAR(200) NOT NULL,
    source_method   VARCHAR(20)   NOT NULL,
    sent_at         DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

INSERT INTO dbo.plans (plan_name, plan_type, monthly_charge, validity_days, is_active) VALUES
    (N'Prepaid Starter 199', 'Prepaid',  199.00, 28, 1),
    (N'Prepaid Value 399',   'Prepaid',  399.00, 56, 1),
    (N'Postpaid Gold 599',   'Postpaid', 599.00, 30, 1),
    (N'Prepaid Legacy 99',   'Prepaid',   99.00, 14, 0);

-- Seed 1,500 subscribers (~501 Prepaid below balance 50) for realistic cursor vs set-based timing.
SET NOCOUNT ON;
DECLARE @Today DATE = CAST(GETDATE() AS DATE);
DECLARE @i INT = 1;

BEGIN TRAN;
WHILE @i <= 1500
BEGIN
    IF @i = 1
    BEGIN
        INSERT INTO dbo.subscribers
            (mobile_number, full_name, plan_id, account_type, balance, validity_end_date, status)
        VALUES
            ('9800000001', N'Subscriber 1', 1, 'Prepaid', 24.50, DATEADD(DAY, 10, @Today), 'Active');
    END
    ELSE IF @i = 10
    BEGIN
        -- Assigned to inactive plan (plan_id = 4) for negative recharge testing.
        INSERT INTO dbo.subscribers
            (mobile_number, full_name, plan_id, account_type, balance, validity_end_date, status)
        VALUES
            ('9800000010', N'Subscriber 10', 4, 'Prepaid', 32.00, DATEADD(DAY, -2, @Today), 'Active');
    END
    ELSE IF @i % 3 = 0
    BEGIN
        INSERT INTO dbo.subscribers
            (mobile_number, full_name, plan_id, account_type, balance, validity_end_date, status)
        VALUES
            ('98' + RIGHT('00000000' + CAST(@i AS VARCHAR(8)), 8),
             N'Subscriber ' + CAST(@i AS NVARCHAR(10)),
             3, 'Postpaid', 0.00, DATEADD(DAY, 15, @Today), 'Active');
    END
    ELSE IF @i % 2 = 0
    BEGIN
        INSERT INTO dbo.subscribers
            (mobile_number, full_name, plan_id, account_type, balance, validity_end_date, status)
        VALUES
            ('98' + RIGHT('00000000' + CAST(@i AS VARCHAR(8)), 8),
             N'Subscriber ' + CAST(@i AS NVARCHAR(10)),
             1, 'Prepaid', CAST((@i % 45) + 3.00 AS DECIMAL(10,2)),
             DATEADD(DAY, (@i % 20) + 1, @Today), 'Active');
    END
    ELSE
    BEGIN
        INSERT INTO dbo.subscribers
            (mobile_number, full_name, plan_id, account_type, balance, validity_end_date, status)
        VALUES
            ('98' + RIGHT('00000000' + CAST(@i AS VARCHAR(8)), 8),
             N'Subscriber ' + CAST(@i AS NVARCHAR(10)),
             2, 'Prepaid', CAST(120.00 + (@i % 300) AS DECIMAL(10,2)),
             DATEADD(DAY, (@i % 45) + 5, @Today), 'Active');
    END;

    SET @i = @i + 1;
END;
COMMIT TRAN;

-- 7 recharges for subscriber 1 so fn_LastFiveRecharges(1) clearly returns the latest 5.
INSERT INTO dbo.recharge_history (subscriber_id, plan_id, amount, recharged_at, channel) VALUES
    (1, 1, 199.00, DATEADD(DAY, -180, SYSDATETIME()), 'UPI'),
    (1, 1, 199.00, DATEADD(DAY, -150, SYSDATETIME()), 'App'),
    (1, 1, 199.00, DATEADD(DAY, -120, SYSDATETIME()), 'Retail'),
    (1, 1, 199.00, DATEADD(DAY,  -90, SYSDATETIME()), 'App'),
    (1, 2, 399.00, DATEADD(DAY,  -60, SYSDATETIME()), 'UPI'),
    (1, 1, 199.00, DATEADD(DAY,  -30, SYSDATETIME()), 'App'),
    (1, 1, 149.00, DATEADD(DAY,   -5, SYSDATETIME()), 'Card'),
    (2, 1, 199.00, DATEADD(DAY,  -20, SYSDATETIME()), 'App'),
    (2, 1, 199.00, DATEADD(DAY,   -4, SYSDATETIME()), 'UPI'),
    (4, 1, 199.00, DATEADD(DAY,  -12, SYSDATETIME()), 'Retail'),
    (5, 2, 399.00, DATEADD(DAY,  -25, SYSDATETIME()), 'UPI'),
    (5, 2, 399.00, DATEADD(DAY,   -3, SYSDATETIME()), 'App');
GO

-- Row-level view hiding Postpaid subscribers.
CREATE OR ALTER VIEW dbo.vw_prepaid_subscribers AS
SELECT
    s.subscriber_id,
    s.mobile_number,
    s.full_name,
    p.plan_name,
    s.balance,
    s.validity_end_date,
    s.status
FROM dbo.subscribers s
JOIN dbo.plans p ON p.plan_id = s.plan_id
WHERE s.account_type = 'Prepaid';
GO

CREATE OR ALTER VIEW dbo.vw_recharge_summary AS
SELECT
    s.subscriber_id,
    s.mobile_number,
    s.account_type,
    COUNT(r.recharge_id) AS recharge_count,
    CAST(ISNULL(SUM(r.amount), 0) AS DECIMAL(12,2)) AS total_recharged,
    MAX(r.recharged_at) AS last_recharged_at
FROM dbo.subscribers s
JOIN dbo.recharge_history r ON r.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.mobile_number, s.account_type;
GO

PRINT '--- Subscriber counts by account type ---';
SELECT account_type, COUNT(*) AS subscriber_count
FROM dbo.subscribers
GROUP BY account_type;

PRINT '--- vw_prepaid_subscribers (top 5) ---';
SELECT TOP 5 * FROM dbo.vw_prepaid_subscribers ORDER BY subscriber_id;

PRINT '--- vw_recharge_summary ---';
SELECT * FROM dbo.vw_recharge_summary ORDER BY total_recharged DESC;
GO

-- Day 9 Set 2: Insurance premium processing schema, seed data, and views

IF DB_ID(N'Day9InsuranceRenewalDB') IS NULL
    CREATE DATABASE Day9InsuranceRenewalDB;
GO

USE Day9InsuranceRenewalDB;
GO

DROP VIEW IF EXISTS dbo.vw_policy_due;
DROP TABLE IF EXISTS dbo.status_log;
DROP TABLE IF EXISTS dbo.renewal_audit;
DROP TABLE IF EXISTS dbo.claims;
DROP TABLE IF EXISTS dbo.policies;
DROP TABLE IF EXISTS dbo.agents;
DROP TABLE IF EXISTS dbo.customers;
GO

CREATE TABLE dbo.customers (
    customer_id   INT IDENTITY(1,1) PRIMARY KEY,
    full_name     NVARCHAR(100) NOT NULL,
    email         NVARCHAR(120) NOT NULL UNIQUE,
    phone         VARCHAR(15)   NOT NULL,
    aadhaar_last4 CHAR(4)       NOT NULL,
    pan_masked    VARCHAR(10)   NOT NULL
);

CREATE TABLE dbo.agents (
    agent_id        INT IDENTITY(1,1) PRIMARY KEY,
    agent_name      NVARCHAR(100) NOT NULL,
    branch_city     NVARCHAR(60)  NOT NULL,
    commission_rate DECIMAL(4,2)  NOT NULL DEFAULT 0.10
);

CREATE TABLE dbo.policies (
    policy_id        INT IDENTITY(1,1) PRIMARY KEY,
    policy_number    VARCHAR(20)   NOT NULL UNIQUE,
    customer_id      INT NOT NULL REFERENCES dbo.customers(customer_id),
    agent_id         INT NOT NULL REFERENCES dbo.agents(agent_id),
    policy_type      VARCHAR(30)   NOT NULL CHECK (policy_type IN ('Health', 'Motor', 'Life', 'Home')),
    sum_insured      DECIMAL(12,2) NOT NULL CHECK (sum_insured > 0),
    annual_premium   DECIMAL(10,2) NOT NULL CHECK (annual_premium > 0),
    claim_free_years INT NOT NULL DEFAULT 0 CHECK (claim_free_years >= 0),
    expiry_date      DATE NOT NULL,
    status           VARCHAR(20)   NOT NULL CHECK (status IN ('Active', 'Lapsed', 'Cancelled'))
);

CREATE TABLE dbo.claims (
    claim_id     INT IDENTITY(1,1) PRIMARY KEY,
    policy_id    INT NOT NULL REFERENCES dbo.policies(policy_id),
    claim_date   DATE NOT NULL,
    claim_amount DECIMAL(10,2) NOT NULL CHECK (claim_amount > 0),
    status       VARCHAR(20)   NOT NULL CHECK (status IN ('Pending', 'Approved', 'Settled', 'Rejected'))
);

CREATE TABLE dbo.renewal_audit (
    audit_id        INT IDENTITY(1,1) PRIMARY KEY,
    policy_id       INT NOT NULL REFERENCES dbo.policies(policy_id),
    old_expiry_date DATE NOT NULL,
    new_expiry_date DATE NOT NULL,
    old_premium     DECIMAL(10,2) NOT NULL,
    renewed_premium DECIMAL(10,2) NOT NULL,
    renewed_at      DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    notes           NVARCHAR(200) NULL
);

CREATE TABLE dbo.status_log (
    log_id        INT IDENTITY(1,1) PRIMARY KEY,
    policy_id     INT NOT NULL REFERENCES dbo.policies(policy_id),
    old_status    VARCHAR(20) NOT NULL,
    new_status    VARCHAR(20) NOT NULL,
    source_method VARCHAR(20) NOT NULL,
    reason        NVARCHAR(200) NOT NULL,
    logged_at     DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

INSERT INTO dbo.customers (full_name, email, phone, aadhaar_last4, pan_masked) VALUES
    (N'Senthil Nathan', N'senthil.n@example.com', '9840011101', '4821', 'ABCDE****F'),
    (N'Lakshmi Devi',   N'lakshmi.d@example.com', '9840011102', '7390', 'BCDEF****G'),
    (N'Ramesh Krishnan',N'ramesh.k@example.com',  '9840011103', '2154', 'CDEFG****H'),
    (N'Sneha Menon',    N'sneha.m@example.com',   '9840011104', '6612', 'DEFGH****J'),
    (N'Harish Balaji',  N'harish.b@example.com',  '9840011105', '9043', 'EFGHI****K'),
    (N'Kavitha Rajan',  N'kavitha.r@example.com', '9840011106', '3378', 'FGHIJ****L'),
    (N'Prakash Nair',   N'prakash.n@example.com', '9840011107', '5502', 'GHIJK****M'),
    (N'Nandini Rao',    N'nandini.r@example.com', '9840011108', '8126', 'HIJKL****N');

INSERT INTO dbo.agents (agent_name, branch_city, commission_rate) VALUES
    (N'Bala Murugan', N'Chennai',   0.12),
    (N'Revathi S',    N'Bengaluru', 0.10),
    (N'Ajay Thomas',  N'Kochi',     0.11);

-- Dates relative to today so due-within-30-days and overdue policies are always present.
DECLARE @Today DATE = CAST(GETDATE() AS DATE);

INSERT INTO dbo.policies
    (policy_number, customer_id, agent_id, policy_type, sum_insured, annual_premium, claim_free_years, expiry_date, status)
VALUES
    ('POL-2026-001', 1, 1, 'Health',  500000.00, 18000.00, 3, DATEADD(DAY,  10, @Today), 'Active'),
    ('POL-2026-002', 2, 1, 'Motor',   800000.00, 22000.00, 0, DATEADD(DAY,  18, @Today), 'Active'),
    ('POL-2026-003', 3, 2, 'Home',   2000000.00, 12500.00, 2, DATEADD(DAY,  25, @Today), 'Active'),
    ('POL-2026-004', 4, 1, 'Health',  750000.00, 21000.00, 1, DATEADD(DAY,   5, @Today), 'Active'),
    ('POL-2026-005', 5, 2, 'Life',   5000000.00, 34000.00, 4, DATEADD(DAY,  45, @Today), 'Active'),
    ('POL-2026-006', 6, 3, 'Motor',   600000.00, 15000.00, 0, DATEADD(DAY, -60, @Today), 'Lapsed'),
    ('POL-2026-007', 7, 2, 'Health',  400000.00, 14000.00, 1, DATEADD(DAY, -12, @Today), 'Active'),
    ('POL-2026-008', 8, 3, 'Motor',   550000.00, 16500.00, 0, DATEADD(DAY, -25, @Today), 'Active'),
    ('POL-2026-009', 1, 3, 'Home',   1500000.00,  9800.00, 2, DATEADD(DAY,  -8, @Today), 'Active'),
    ('POL-2026-010', 2, 2, 'Health',  600000.00, 19500.00, 2, DATEADD(DAY,  14, @Today), 'Active');

INSERT INTO dbo.claims (policy_id, claim_date, claim_amount, status) VALUES
    (2,  DATEADD(DAY, -10, @Today), 45000.00, 'Pending'),
    (3,  DATEADD(DAY, -40, @Today), 12000.00, 'Rejected'),
    (10, DATEADD(DAY, -90, @Today), 60000.00, 'Settled');
GO

-- Shows policies due in the next 30 days while excluding aadhaar_last4 and pan_masked.
CREATE OR ALTER VIEW dbo.vw_policy_due AS
SELECT
    p.policy_id,
    p.policy_number,
    p.policy_type,
    c.full_name AS customer_name,
    c.email     AS customer_email,
    a.agent_name,
    a.branch_city,
    p.sum_insured,
    p.annual_premium,
    p.claim_free_years,
    p.expiry_date,
    DATEDIFF(DAY, CAST(GETDATE() AS DATE), p.expiry_date) AS days_until_due
FROM dbo.policies p
JOIN dbo.customers c ON c.customer_id = p.customer_id
JOIN dbo.agents a    ON a.agent_id    = p.agent_id
WHERE p.status = 'Active'
  AND p.expiry_date BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, 30, CAST(GETDATE() AS DATE));
GO

PRINT '--- vw_policy_due (next 30 days, sensitive columns excluded) ---';
SELECT * FROM dbo.vw_policy_due ORDER BY days_until_due;
GO

/* ============================================================================
   Day 5 - Set 2: Bank Branch Accounts and Customer Activity
   Target Engine: Microsoft SQL Server 2025 (T-SQL)
   Script: seed_data.sql
   Purpose: Seeds >= 10 rows per table, performs INSERT, UPDATE, and DELETE,
            and filters accounts opened in the last quarter above a threshold
            using WHERE with AND, OR, IN, and BETWEEN.
   ============================================================================ */

USE BankBranchDB;
GO

/* 1. Seed Branches (10 rows; IDENTITY starts at 100) */
INSERT INTO dbo.Branches (branch_code, branch_name, city, ifsc_code) VALUES
    ('BR-CHN-01', N'Chennai Anna Nagar',     N'Chennai',    'HXBK0000101'),
    ('BR-BLR-01', N'Bengaluru Indiranagar',  N'Bengaluru',  'HXBK0000102'),
    ('BR-MUM-01', N'Mumbai Bandra West',     N'Mumbai',     'HXBK0000103'),
    ('BR-HYD-01', N'Hyderabad Banjara Hills',N'Hyderabad',  'HXBK0000104'),
    ('BR-PUN-01', N'Pune Koregaon Park',     N'Pune',       'HXBK0000105'),
    ('BR-DEL-01', N'New Delhi Connaught',    N'New Delhi',  'HXBK0000106'),
    ('BR-KOL-01', N'Kolkata Park Street',    N'Kolkata',    'HXBK0000107'),
    ('BR-CBE-01', N'Coimbatore Race Course', N'Coimbatore', 'HXBK0000108'),
    ('BR-AHM-01', N'Ahmedabad Navrangpura',  N'Ahmedabad',  'HXBK0000109'),
    ('BR-KOC-01', N'Kochi MG Road',          N'Kochi',      'HXBK0000110');
GO

/* 2. Seed RelationshipManagers (10 rows) */
INSERT INTO dbo.RelationshipManagers (employee_code, full_name, email, branch_id) VALUES
    ('RM-001', N'Kavitha Raman',     N'kavitha.raman@hxbk.example',     100),
    ('RM-002', N'Rohan Kulkarni',    N'rohan.kulkarni@hxbk.example',    101),
    ('RM-003', N'Neha Deshmukh',     N'neha.deshmukh@hxbk.example',     102),
    ('RM-004', N'Siddharth Reddy',   N'siddharth.reddy@hxbk.example',   103),
    ('RM-005', N'Priya Joshi',       N'priya.joshi@hxbk.example',       104),
    ('RM-006', N'Vikram Malhotra',   N'vikram.malhotra@hxbk.example',   105),
    ('RM-007', N'Ananya Chatterjee', N'ananya.chatterjee@hxbk.example', 106),
    ('RM-008', N'Karthik Subramanian',N'karthik.s@hxbk.example',        107),
    ('RM-009', N'Meera Patel',       N'meera.patel@hxbk.example',       108),
    ('RM-010', N'Arjun Menon',       N'arjun.menon@hxbk.example',       109);
GO

/* 3. Seed Customers (10 rows) */
INSERT INTO dbo.Customers (customer_code, full_name, email, phone, address, city) VALUES
    ('C-5001', N'Aravind Narayanan', N'aravind.n@mail.example', '+91-9840111001', N'14 2nd Avenue, Anna Nagar',     N'Chennai'),
    ('C-5002', N'Divya Krishnan',    N'divya.k@mail.example',   '+91-9840111002', N'22 12th Main, Indiranagar',     N'Bengaluru'),
    ('C-5003', N'Ritesh Shah',       N'ritesh.s@mail.example',  '+91-9820111003', N'7 Hill Road, Bandra West',      N'Mumbai'),
    ('C-5004', N'Sneha Rao',         N'sneha.r@mail.example',   '+91-9849111004', N'88 Road No 12, Banjara Hills',  N'Hyderabad'),
    ('C-5005', N'Amitabh Gokhale',   N'amitabh.g@mail.example', '+91-9822111005', N'5 North Main, Koregaon Park',   N'Pune'),
    ('C-5006', N'Pooja Verma',       N'pooja.v@mail.example',   '+91-9811111006', N'31 Janpath Marg',               N'New Delhi'),
    ('C-5007', N'Sourav Sen',        N'sourav.s@mail.example',  '+91-9830111007', N'19 Park Street',                N'Kolkata'),
    ('C-5008', N'Lakshmi Priya',     N'lakshmi.p@mail.example', '+91-9894111008', N'45 Race Course Rd',             N'Coimbatore'),
    ('C-5009', N'Harshvardhan Modi', N'harsh.m@mail.example',   '+91-9825111009', N'11 CG Road, Navrangpura',       N'Ahmedabad'),
    ('C-5010', N'Nisha Thomas',      N'nisha.t@mail.example',   '+91-9847111010', N'60 MG Road, Ernakulam',         N'Kochi');
GO

/* 4. Seed Accounts (12 rows; IDENTITY starts at 1000) */
INSERT INTO dbo.Accounts (account_number, manager_id, account_type, balance, opened_date, status) VALUES
    ('HX0001000001', 1, 'Savings',      145000.00, '2026-07-18', 'Active'),
    ('HX0001000002', 2, 'Salary',        82500.00, '2026-08-05', 'Active'),
    ('HX0001000003', 3, 'Current',      -12000.00, '2026-04-12', 'Active'),   /* allowed OD on Current */
    ('HX0001000004', 4, 'Savings',       42000.00, '2026-09-10', 'Active'),
    ('HX0001000005', 5, 'FixedDeposit', 500000.00, '2026-07-29', 'Active'),
    ('HX0001000006', 6, 'Savings',      210000.00, '2026-09-25', 'Active'),
    ('HX0001000007', 7, 'Salary',        35000.00, '2025-11-14', 'Dormant'),
    ('HX0001000008', 8, 'Savings',       96000.00, '2026-08-22', 'Active'),
    ('HX0001000009', 9, 'Current',      320000.00, '2026-09-03', 'Active'),
    ('HX0001000010',10, 'Savings',        1500.00, '2025-05-01', 'Closed'),
    ('HX0001000011', 1, 'FixedDeposit', 250000.00, '2026-02-15', 'Active'),
    ('HX0001000012', 2, 'Savings',       18000.00, '2026-08-19', 'Active');
GO

/* 5. Seed AccountHolders (12 rows, including one joint holder on account 1000) */
INSERT INTO dbo.AccountHolders (account_id, customer_id, holder_role, added_date) VALUES
    (1000, 1, 'Primary', '2026-07-18'),
    (1000, 2, 'Joint',   '2026-07-18'),
    (1001, 2, 'Primary', '2026-08-05'),
    (1002, 3, 'Primary', '2026-04-12'),
    (1003, 4, 'Primary', '2026-09-10'),
    (1004, 5, 'Primary', '2026-07-29'),
    (1005, 6, 'Primary', '2026-09-25'),
    (1006, 7, 'Primary', '2025-11-14'),
    (1007, 8, 'Primary', '2026-08-22'),
    (1008, 9, 'Primary', '2026-09-03'),
    (1009,10, 'Primary', '2025-05-01'),
    (1010, 1, 'Primary', '2026-02-15');
GO

INSERT INTO dbo.AccountHolders (account_id, customer_id, holder_role, added_date) VALUES
    (1011, 2, 'Primary', '2026-08-19');
GO

/* 6. Seed Transactions (12 rows) */
INSERT INTO dbo.Transactions (account_id, txn_type, amount, description, txn_timestamp) VALUES
    (1000, 'Credit',  50000.00, N'NEFT Salary Bonus',             '2026-09-01T09:10:00'),
    (1000, 'Debit',    5000.00, N'ATM Cash Withdrawal',           '2026-09-10T18:22:00'),
    (1001, 'Credit',  82500.00, N'Monthly Payroll Credit',        '2026-09-30T08:00:00'),
    (1002, 'Debit',   12000.00, N'Vendor Overdraft Settlement',   '2026-09-18T11:45:00'),
    (1003, 'Credit',  42000.00, N'Opening Deposit',               '2026-09-10T10:30:00'),
    (1004, 'Credit', 500000.00, N'FD Principal Funding',          '2026-07-29T12:15:00'),
    (1005, 'Credit', 210000.00, N'RTGS Transfer In',              '2026-09-25T14:05:00'),
    (1006, 'Debit',    1200.00, N'Annual Maintenance Fee',        '2026-06-01T06:00:00'),
    (1007, 'Credit',  96000.00, N'Business Consulting Receipt',   '2026-08-22T15:40:00'),
    (1008, 'Credit', 320000.00, N'Merchant Settlement Batch',     '2026-09-03T16:55:00'),
    (1009, 'Debit',    3500.00, N'Closure Payout Transfer',       '2026-01-10T13:10:00'),
    (1011, 'Credit',  18000.00, N'UPI Deposit',                   '2026-08-25T19:05:00');
GO

/* 7. DML Demo: INSERT, UPDATE, and DELETE */
INSERT INTO dbo.Transactions (account_id, txn_type, amount, description, txn_timestamp)
VALUES (1000, 'Credit', 10000.00, N'Dividend Credit', '2026-10-12T10:00:00');

UPDATE dbo.Accounts
SET balance = balance + 10000.00
WHERE account_number = 'HX0001000001';

/* Remove the closed, inactive zero-activity test account after verifying status */
DELETE FROM dbo.Accounts
WHERE account_number = 'HX0001000010' AND status = 'Closed';
GO

/* 8. Query: Accounts opened in the last quarter (Q3 2026: 2026-07-01 to 2026-09-30)
      with balance above threshold (50,000), demonstrating AND, OR, IN, BETWEEN. */
SELECT
    a.account_number,
    a.account_type,
    b.branch_name,
    rm.full_name AS relationship_manager,
    a.balance,
    a.opened_date,
    a.status
FROM dbo.Accounts AS a
INNER JOIN dbo.RelationshipManagers AS rm ON rm.manager_id = a.manager_id
INNER JOIN dbo.Branches AS b ON b.branch_id = rm.branch_id
WHERE a.opened_date BETWEEN '2026-07-01' AND '2026-09-30'
  AND a.account_type IN ('Savings', 'Current', 'FixedDeposit', 'Salary')
  AND (
        a.balance > 50000.00
        OR (a.account_type = 'Savings' AND a.status = 'Active' AND a.balance >= 40000.00)
      )
ORDER BY a.balance DESC;
GO

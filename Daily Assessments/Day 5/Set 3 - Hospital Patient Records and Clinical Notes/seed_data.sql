/* ============================================================================
   Day 5 - Set 3: Hospital Patient Records and Clinical Notes
   Target Engine: Microsoft SQL Server 2025 (T-SQL)
   Script: seed_data.sql
   Purpose: Seeds >= 10 rows per table (including dbo.Invoices after rename),
            demonstrates INSERT/UPDATE/DELETE, and queries patients visited in
            a given month and doctors in a department using WHERE and LIKE.
   ============================================================================ */

USE HospitalRecordsDB;
GO

/* 1. Seed Departments (10 rows) */
INSERT INTO dbo.Departments (dept_name, floor_number, phone_ext) VALUES
    (N'Cardiology',        3, '301'),
    (N'Neurology',         4, '401'),
    (N'Orthopaedics',      2, '201'),
    (N'Paediatrics',       1, '101'),
    (N'Dermatology',       2, '205'),
    (N'General Medicine',  1, '108'),
    (N'ENT',               3, '306'),
    (N'Ophthalmology',     5, '501'),
    (N'Pulmonology',       4, '408'),
    (N'Emergency Care',    0, '001');
GO

/* 2. Seed Doctors (10 rows) */
INSERT INTO dbo.Doctors (doctor_code, full_name, specialty, department_id) VALUES
    ('DR-101', N'Dr. Sundar Narayanan',  N'Interventional Cardiology', 1),
    ('DR-102', N'Dr. Revathi Subramanian',N'Electrophysiology',        1),
    ('DR-103', N'Dr. Mahesh Iyer',       N'Stroke & Neurocare',        2),
    ('DR-104', N'Dr. Farhan Ahmed',      N'Joint Replacement',         3),
    ('DR-105', N'Dr. Preeti Nair',       N'Child Healthcare',          4),
    ('DR-106', N'Dr. Shalini Rao',       N'Clinical Dermatology',      5),
    ('DR-107', N'Dr. Ramesh Gupta',      N'Internal Medicine',         6),
    ('DR-108', N'Dr. Deepika Menon',     N'ENT Surgery',               7),
    ('DR-109', N'Dr. Ajay Kulkarni',     N'Retina Specialist',         8),
    ('DR-110', N'Dr. Kavya Krishnan',    N'Respiratory Medicine',      9);
GO

/* 3. Seed Patients (10 rows; includes insurance_id added via ALTER TABLE) */
INSERT INTO dbo.Patients (mrn, full_name, date_of_birth, phone, address, insurance_id) VALUES
    ('MRN-2026-001', N'Vignesh Kumar',     '1988-03-14', '+91-9840200001', N'10 Velachery Main Rd, Chennai',    'INS-HL-7701'),
    ('MRN-2026-002', N'Anitha Rajendran',  '1992-07-22', '+91-9840200002', N'44 Indiranagar 100ft Rd, Blr',     'INS-HL-7702'),
    ('MRN-2026-003', N'Manoj Tiwari',      '1975-11-05', '+91-9820200003', N'19 Powai Lake Rd, Mumbai',         NULL),
    ('MRN-2026-004', N'Keerthi Balaji',    '2018-01-30', '+91-9840200004', N'7 Adyar 4th Main, Chennai',        'INS-HL-7704'),
    ('MRN-2026-005', N'Suresh Babu',       '1969-09-18', '+91-9849200005', N'82 Jubilee Hills, Hyderabad',      'INS-HL-7705'),
    ('MRN-2026-006', N'Nandini Sharma',    '1995-05-12', '+91-9811200006', N'23 Saket District, New Delhi',     NULL),
    ('MRN-2026-007', N'Prakash Joshi',     '1982-12-01', '+91-9822200007', N'51 Aundh Road, Pune',              'INS-HL-7707'),
    ('MRN-2026-008', N'Bhavna Patel',      '1990-04-27', '+91-9825200008', N'14 Satellite Area, Ahmedabad',     'INS-HL-7708'),
    ('MRN-2026-009', N'Raghavendra Rao',   '1963-06-09', '+91-9840200009', N'9 Mylapore Tank Rd, Chennai',      'INS-HL-7709'),
    ('MRN-2026-010', N'Aishwarya Menon',   '1998-10-16', '+91-9847200010', N'33 Panampilly Nagar, Kochi',       NULL);
GO

/* 4. Seed Visits (12 rows) */
INSERT INTO dbo.Visits (patient_id, doctor_id, visit_date, diagnosis, prescription, visit_status) VALUES
    (1, 1, '2026-09-03', N'Hypertension Stage 1',     N'Amlodipine 5mg OD',          'Completed'),
    (2, 3, '2026-09-07', N'Migraine with Aura',       N'Sumatriptan 50mg PRN',       'Completed'),
    (3, 4, '2026-09-12', N'Knee Osteoarthritis',      N'Physiotherapy + Diclofenac', 'FollowUp'),
    (4, 5, '2026-09-15', N'Seasonal Viral Fever',     N'Paracetamol syrup 5ml TDS',  'Completed'),
    (5, 2, '2026-09-21', N'Atrial Fibrillation',      N'Apixaban 5mg BD',            'Open'),
    (6, 6, '2026-09-28', N'Contact Dermatitis',       N'Hydrocortisone 1% cream',    'Completed'),
    (7, 7, '2026-08-19', N'Type 2 Diabetes Review',   N'Metformin 500mg BD',         'Completed'),
    (8, 8, '2026-08-25', N'Acute Sinusitis',          N'Saline nasal spray',         'Completed'),
    (9, 1, '2026-09-29', N'Chest Discomfort Evaluation', N'ECG + Aspirin 75mg',      'Open'),
    (10,10,'2026-10-02', N'Mild Bronchial Asthma',    N'Budecort inhaler PRN',       'Open'),
    (1, 9, '2026-10-05', N'Routine Retinal Check',    N'Lubricant eye drops',        'Completed'),
    (2, 6, '2026-10-10', N'Eczema Flare-up',          N'Ceramide moisturiser BD',    'Cancelled');
GO

/* 5. Seed Invoices (renamed from dbo.Billing; 12 rows) */
INSERT INTO dbo.Invoices (visit_id, bill_amount, bill_status, issued_date) VALUES
    (1,  2500.00, 'Paid',             '2026-09-03'),
    (2,  3200.00, 'Paid',             '2026-09-07'),
    (3,  6800.00, 'InsurancePending', '2026-09-12'),
    (4,   950.00, 'Paid',             '2026-09-15'),
    (5, 14500.00, 'Open',             '2026-09-21'),
    (6,  1200.00, 'Paid',             '2026-09-28'),
    (7,  1800.00, 'Paid',             '2026-08-19'),
    (8,  1500.00, 'Paid',             '2026-08-25'),
    (9,  8400.00, 'Open',             '2026-09-29'),
    (10, 2900.00, 'Open',             '2026-10-02'),
    (11, 1600.00, 'Paid',             '2026-10-05'),
    (12,    0.00, 'Waived',           '2026-10-10');
GO

/* 6. DML Demo: INSERT, UPDATE, and DELETE */
INSERT INTO dbo.Visits (patient_id, doctor_id, visit_date, diagnosis, prescription, visit_status)
VALUES (3, 7, '2026-10-11', N'Follow-up Check', N'Vitamin D3 weekly', 'Open');

DECLARE @NewVisitId INT = SCOPE_IDENTITY();
INSERT INTO dbo.Invoices (visit_id, bill_amount, bill_status, issued_date)
VALUES (@NewVisitId, 800.00, 'Open', '2026-10-11');

/* Update bill status after payment */
UPDATE dbo.Invoices
SET bill_status = 'Paid'
WHERE visit_id = 5;

/* Delete the cancelled visit (cascades to its waived invoice) */
DELETE FROM dbo.Visits
WHERE visit_status = 'Cancelled';
GO

/* 7. Query A: Retrieve patients who visited in September 2026 using WHERE */
SELECT
    p.mrn,
    p.full_name AS patient_name,
    v.visit_date,
    v.diagnosis,
    d.full_name AS doctor_name,
    v.visit_status
FROM dbo.Visits AS v
INNER JOIN dbo.Patients AS p ON p.patient_id = v.patient_id
INNER JOIN dbo.Doctors  AS d ON d.doctor_id  = v.doctor_id
WHERE v.visit_date >= '2026-09-01'
  AND v.visit_date <  '2026-10-01'
ORDER BY v.visit_date;
GO

/* 8. Query B: Retrieve doctors of a department using WHERE and LIKE */
SELECT
    d.doctor_code,
    d.full_name AS doctor_name,
    d.specialty,
    dept.dept_name
FROM dbo.Doctors AS d
INNER JOIN dbo.Departments AS dept ON dept.department_id = d.department_id
WHERE dept.dept_name LIKE N'Cardio%'
   OR d.specialty LIKE N'%Cardio%'
ORDER BY d.full_name;
GO

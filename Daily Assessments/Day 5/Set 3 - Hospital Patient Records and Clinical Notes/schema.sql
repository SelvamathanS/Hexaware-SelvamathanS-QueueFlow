/* ============================================================================
   Day 5 - Set 3: Hospital Patient Records and Clinical Notes
   Target Engine: Microsoft SQL Server 2025 (T-SQL)
   Script: schema.sql
   Purpose: Creates HospitalRecordsDB with 3NF tables (Departments, Doctors,
            Patients, Visits, Billing), date/amount/default constraints, and
            demonstrates ALTER TABLE (add column, rename table, drop constraint).
   ============================================================================ */

IF DB_ID(N'HospitalRecordsDB') IS NULL
BEGIN
    CREATE DATABASE HospitalRecordsDB;
END;
GO

USE HospitalRecordsDB;
GO

DROP TABLE IF EXISTS dbo.Invoices;
DROP TABLE IF EXISTS dbo.Billing;
DROP TABLE IF EXISTS dbo.Visits;
DROP TABLE IF EXISTS dbo.Doctors;
DROP TABLE IF EXISTS dbo.Patients;
DROP TABLE IF EXISTS dbo.Departments;
GO

/* 1. Departments */
CREATE TABLE dbo.Departments (
    department_id   INT             IDENTITY(1, 1) NOT NULL,
    dept_name       NVARCHAR(100)   NOT NULL,
    floor_number    INT             NOT NULL,
    phone_ext       VARCHAR(10)     NULL,
    CONSTRAINT PK_Departments PRIMARY KEY CLUSTERED (department_id),
    CONSTRAINT UQ_Departments_Name UNIQUE (dept_name),
    CONSTRAINT CK_Departments_Floor CHECK (floor_number BETWEEN 0 AND 20)
);
GO

/* 2. Doctors */
CREATE TABLE dbo.Doctors (
    doctor_id       INT             IDENTITY(1, 1) NOT NULL,
    doctor_code     VARCHAR(15)     NOT NULL,
    full_name       NVARCHAR(120)   NOT NULL,
    specialty       NVARCHAR(100)   NOT NULL,
    department_id   INT             NOT NULL,
    CONSTRAINT PK_Doctors PRIMARY KEY CLUSTERED (doctor_id),
    CONSTRAINT UQ_Doctors_Code UNIQUE (doctor_code),
    CONSTRAINT FK_Doctors_Departments FOREIGN KEY (department_id)
        REFERENCES dbo.Departments (department_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);
GO

/* 3. Patients */
CREATE TABLE dbo.Patients (
    patient_id      INT             IDENTITY(1, 1) NOT NULL,
    mrn             VARCHAR(20)     NOT NULL, /* Medical Record Number */
    full_name       NVARCHAR(120)   NOT NULL,
    date_of_birth   DATE            NOT NULL,
    phone           VARCHAR(20)     NOT NULL,
    address         NVARCHAR(250)   NOT NULL,
    CONSTRAINT PK_Patients PRIMARY KEY CLUSTERED (patient_id),
    CONSTRAINT UQ_Patients_MRN UNIQUE (mrn),
    CONSTRAINT CK_Patients_DOB CHECK (date_of_birth >= '1900-01-01' AND date_of_birth <= CAST(SYSUTCDATETIME() AS DATE))
);
GO

/* 4. Visits */
CREATE TABLE dbo.Visits (
    visit_id        INT             IDENTITY(1, 1) NOT NULL,
    patient_id      INT             NOT NULL,
    doctor_id       INT             NOT NULL,
    visit_date      DATE            NOT NULL,
    diagnosis       NVARCHAR(200)   NOT NULL,
    prescription    NVARCHAR(300)   NULL,
    visit_status    VARCHAR(20)     NOT NULL
        CONSTRAINT DF_Visits_Status DEFAULT ('Open'),
    CONSTRAINT PK_Visits PRIMARY KEY CLUSTERED (visit_id),
    CONSTRAINT CK_Visits_ValidDate CHECK (
        visit_date >= '2020-01-01'
        AND visit_date <= CAST(SYSUTCDATETIME() AS DATE)
    ),
    CONSTRAINT CK_Visits_Status CHECK (visit_status IN ('Open', 'Completed', 'FollowUp', 'Cancelled')),
    /* Legacy rule kept temporarily to demonstrate ALTER TABLE ... DROP CONSTRAINT */
    CONSTRAINT CK_Visits_DiagnosisMinLen CHECK (LEN(diagnosis) >= 3),
    CONSTRAINT FK_Visits_Patients FOREIGN KEY (patient_id)
        REFERENCES dbo.Patients (patient_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT FK_Visits_Doctors FOREIGN KEY (doctor_id)
        REFERENCES dbo.Doctors (doctor_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
GO

/* 5. Billing (renamed to Invoices below via sp_rename) */
CREATE TABLE dbo.Billing (
    bill_id         INT             IDENTITY(1, 1) NOT NULL,
    visit_id        INT             NOT NULL,
    bill_amount     DECIMAL(12, 2)  NOT NULL,
    bill_status     VARCHAR(20)     NOT NULL
        CONSTRAINT DF_Billing_Status DEFAULT ('Open'),
    issued_date     DATE            NOT NULL
        CONSTRAINT DF_Billing_IssuedDate DEFAULT (CAST(SYSUTCDATETIME() AS DATE)),
    CONSTRAINT PK_Billing PRIMARY KEY CLUSTERED (bill_id),
    CONSTRAINT UQ_Billing_VisitId UNIQUE (visit_id),
    CONSTRAINT CK_Billing_NonNegative CHECK (bill_amount >= 0.00),
    CONSTRAINT CK_Billing_Status CHECK (bill_status IN ('Open', 'Paid', 'Waived', 'InsurancePending')),
    CONSTRAINT FK_Billing_Visits FOREIGN KEY (visit_id)
        REFERENCES dbo.Visits (visit_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION
);
GO

/* ============================================================================
   6. ALTER TABLE & sp_rename Demonstrations
   ============================================================================ */

/* 6a. Add nullable insurance_id column to dbo.Patients */
ALTER TABLE dbo.Patients
    ADD insurance_id VARCHAR(30) NULL;
GO

/* 6b. Rename table dbo.Billing -> dbo.Invoices */
EXEC sp_rename N'dbo.Billing', N'Invoices';
GO

/* 6c. Drop temporary CHECK constraint CK_Visits_DiagnosisMinLen */
ALTER TABLE dbo.Visits
    DROP CONSTRAINT CK_Visits_DiagnosisMinLen;
GO

/* Verify resulting schema metadata */
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'Patients' AND COLUMN_NAME = 'insurance_id';

SELECT name AS table_name
FROM sys.tables
WHERE name IN ('Billing', 'Invoices');

SELECT name AS remaining_visit_check_constraints
FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID('dbo.Visits');
GO

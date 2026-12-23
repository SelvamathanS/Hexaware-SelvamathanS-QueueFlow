-- Day 10 Set 3: Hospital bed capacity control and admission audit triggers (Day10HospitalBedDB)

IF DB_ID(N'Day10HospitalBedDB') IS NULL
    CREATE DATABASE Day10HospitalBedDB;
GO

USE Day10HospitalBedDB;
GO

DROP TABLE IF EXISTS dbo.admission_audit;
DROP TABLE IF EXISTS dbo.admissions;
DROP TABLE IF EXISTS dbo.wards;
GO

CREATE TABLE dbo.wards (
    ward_id       INT PRIMARY KEY,
    ward_name     NVARCHAR(50) NOT NULL UNIQUE,
    capacity      INT NOT NULL CHECK (capacity > 0),
    occupied_beds INT NOT NULL CHECK (occupied_beds >= 0)
);

CREATE TABLE dbo.admissions (
    admission_id INT IDENTITY(1,1) PRIMARY KEY,
    ward_id      INT NOT NULL REFERENCES dbo.wards(ward_id),
    patient_name NVARCHAR(100) NOT NULL,
    status       VARCHAR(20) NOT NULL DEFAULT 'ADMITTED' CHECK (status IN ('ADMITTED', 'DISCHARGED')),
    admitted_at  DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.admission_audit (
    audit_id     INT IDENTITY(1,1) PRIMARY KEY,
    action_type  VARCHAR(10) NOT NULL,
    admission_id INT NOT NULL,
    ward_id      INT NOT NULL,
    patient_name NVARCHAR(100) NOT NULL,
    old_status   VARCHAR(20) NULL,
    new_status   VARCHAR(20) NULL,
    changed_by   NVARCHAR(128) NOT NULL,
    changed_at   DATETIME2(3) NOT NULL
);
GO

INSERT INTO dbo.wards (ward_id, ward_name, capacity, occupied_beds)
VALUES
    (1, N'ICU',        2, 2), -- full
    (2, N'General',    5, 4), -- 1 free
    (3, N'Pediatrics', 3, 2); -- 1 free
GO

-- Validates total incoming admissions per ward before updating occupied_beds.
CREATE OR ALTER TRIGGER dbo.trg_block_full_ward
ON dbo.admissions
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM (
            SELECT ward_id, COUNT(*) AS incoming_count
            FROM inserted
            GROUP BY ward_id
        ) AS inc
        INNER JOIN dbo.wards AS w ON w.ward_id = inc.ward_id
        WHERE w.occupied_beds + inc.incoming_count > w.capacity
    )
    BEGIN
        THROW 52001, 'Ward capacity exceeded. Entire admission statement rolled back.', 1;
    END;

    UPDATE w
    SET w.occupied_beds = w.occupied_beds + inc.incoming_count
    FROM dbo.wards AS w
    INNER JOIN (
        SELECT ward_id, COUNT(*) AS incoming_count
        FROM inserted
        GROUP BY ward_id
    ) AS inc ON inc.ward_id = w.ward_id;
END;
GO

-- Records every INSERT, UPDATE, and DELETE on admissions.
CREATE OR ALTER TRIGGER dbo.trg_admission_audit
ON dbo.admissions
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.admission_audit
            (action_type, admission_id, ward_id, patient_name, old_status, new_status, changed_by, changed_at)
        SELECT
            'UPDATE', i.admission_id, i.ward_id, i.patient_name, d.status, i.status, ORIGINAL_LOGIN(), SYSDATETIME()
        FROM inserted AS i
        INNER JOIN deleted AS d ON d.admission_id = i.admission_id;
    END
    ELSE IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO dbo.admission_audit
            (action_type, admission_id, ward_id, patient_name, old_status, new_status, changed_by, changed_at)
        SELECT
            'INSERT', i.admission_id, i.ward_id, i.patient_name, NULL, i.status, ORIGINAL_LOGIN(), SYSDATETIME()
        FROM inserted AS i;
    END
    ELSE IF EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO dbo.admission_audit
            (action_type, admission_id, ward_id, patient_name, old_status, new_status, changed_by, changed_at)
        SELECT
            'DELETE', d.admission_id, d.ward_id, d.patient_name, d.status, NULL, ORIGINAL_LOGIN(), SYSDATETIME()
        FROM deleted AS d;
    END
END;
GO

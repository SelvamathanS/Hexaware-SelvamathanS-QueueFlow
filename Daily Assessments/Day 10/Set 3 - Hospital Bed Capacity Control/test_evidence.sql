-- Day 10 Set 3: Test evidence for hospital bed capacity triggers

USE Day10HospitalBedDB;
GO

SELECT 'INITIAL WARDS' AS stage, * FROM dbo.wards ORDER BY ward_id;

-- 1. Single valid admission into General (fills 5/5)
INSERT INTO dbo.admissions (ward_id, patient_name)
VALUES (2, N'Kiran Kumar');

SELECT 'AFTER GENERAL ADMISSION' AS stage, * FROM dbo.wards ORDER BY ward_id;
GO

-- 2. Single admission into full ICU (2/2) -> blocked and rolled back
BEGIN TRY
    INSERT INTO dbo.admissions (ward_id, patient_name)
    VALUES (1, N'Anita Sharma');
END TRY
BEGIN CATCH
    DECLARE @err_icu INT = ERROR_NUMBER(), @msg_icu NVARCHAR(4000) = ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT @err_icu AS error_number, @msg_icu AS error_message;
END CATCH;
GO

-- 3. Multi-row insert: Pediatrics (2/3 -> valid) + General (5/5 -> exceeds capacity)
-- Both rows roll back, so Pediatrics stays 2/3.
BEGIN TRY
    INSERT INTO dbo.admissions (ward_id, patient_name)
    VALUES
        (3, N'Baby Aarav'),
        (2, N'Suresh Babu');
END TRY
BEGIN CATCH
    DECLARE @err_batch INT = ERROR_NUMBER(), @msg_batch NVARCHAR(4000) = ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT @err_batch AS error_number, @msg_batch AS error_message;
END CATCH;

SELECT 'AFTER ROLLBACK TESTS' AS stage, * FROM dbo.wards ORDER BY ward_id;
GO

-- 4. Update and delete the valid General admission to verify admission_audit
UPDATE dbo.admissions
SET status = 'DISCHARGED'
WHERE patient_name = N'Kiran Kumar';

DELETE FROM dbo.admissions
WHERE patient_name = N'Kiran Kumar';
GO

SELECT * FROM dbo.wards ORDER BY ward_id;
SELECT * FROM dbo.admissions ORDER BY admission_id;
SELECT * FROM dbo.admission_audit ORDER BY audit_id;
GO

-- Day 9 Set 2: Cursor vs set-based lapsing of overdue active policies

USE Day9InsuranceRenewalDB;
GO

-- Reset previously logged policies so re-running cursor.sql processes the same overdue set.
UPDATE p
SET p.status = 'Active'
FROM dbo.policies p
JOIN dbo.status_log sl ON sl.policy_id = p.policy_id
WHERE sl.new_status = 'Lapsed';

DELETE FROM dbo.status_log;
GO

-- 1. Cursor approach
PRINT '--- Cursor approach ---';
DECLARE @PolicyId INT;
DECLARE @OldStatus VARCHAR(20);
DECLARE @Today DATE = CAST(GETDATE() AS DATE);

DECLARE lapsed_cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT policy_id, status
    FROM dbo.policies
    WHERE status = 'Active'
      AND expiry_date < @Today
    ORDER BY policy_id;

OPEN lapsed_cur;
FETCH NEXT FROM lapsed_cur INTO @PolicyId, @OldStatus;

WHILE @@FETCH_STATUS = 0
BEGIN
    UPDATE dbo.policies
    SET status = 'Lapsed'
    WHERE policy_id = @PolicyId;

    INSERT INTO dbo.status_log (policy_id, old_status, new_status, source_method, reason)
    VALUES (@PolicyId, @OldStatus, 'Lapsed', 'Cursor', N'Policy expiry date passed without renewal');

    FETCH NEXT FROM lapsed_cur INTO @PolicyId, @OldStatus;
END;

CLOSE lapsed_cur;
DEALLOCATE lapsed_cur;

-- Reset the exact policies flagged by the cursor back to Active so the set-based run processes the same set.
UPDATE p
SET p.status = 'Active'
FROM dbo.policies p
JOIN dbo.status_log sl ON sl.policy_id = p.policy_id
WHERE sl.source_method = 'Cursor';

-- 2. Set-based rewrite using a table variable because status_log holds a foreign key to policies.
PRINT '--- Set-based approach ---';
DECLARE @UpdatedPolicies TABLE (
    policy_id  INT NOT NULL,
    old_status VARCHAR(20) NOT NULL
);

BEGIN TRAN;

UPDATE dbo.policies
SET status = 'Lapsed'
OUTPUT deleted.policy_id, deleted.status INTO @UpdatedPolicies (policy_id, old_status)
WHERE status = 'Active'
  AND expiry_date < @Today;

INSERT INTO dbo.status_log (policy_id, old_status, new_status, source_method, reason)
SELECT
    policy_id,
    old_status,
    'Lapsed',
    'SetBased',
    N'Policy expiry date passed without renewal'
FROM @UpdatedPolicies;

COMMIT TRAN;

SELECT source_method, COUNT(*) AS policies_lapsed
FROM dbo.status_log
GROUP BY source_method
ORDER BY source_method;

SELECT log_id, policy_id, old_status, new_status, source_method, reason
FROM dbo.status_log
ORDER BY source_method, policy_id;
GO

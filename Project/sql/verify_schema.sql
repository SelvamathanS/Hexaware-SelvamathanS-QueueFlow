-- Verify row counts, constraints (valid + invalid), and index usage
USE QueueFlowDB;
GO

SELECT 'Agent' AS TableName, COUNT(*) AS TotalRows FROM dbo.Agent
UNION ALL SELECT 'Skill', COUNT(*) FROM dbo.Skill
UNION ALL SELECT 'AgentSkill', COUNT(*) FROM dbo.AgentSkill
UNION ALL SELECT 'Customer', COUNT(*) FROM dbo.Customer
UNION ALL SELECT 'Request', COUNT(*) FROM dbo.Request
UNION ALL SELECT 'RoutingDecision', COUNT(*) FROM dbo.RoutingDecision;
GO

-- 1. DEFAULT check (valid insert omitting Status, Tier, Priority)
BEGIN TRAN;
INSERT INTO dbo.Agent (FirstName, LastName) VALUES ('Test', 'Agent');
SELECT FirstName, LastName, Status FROM dbo.Agent WHERE FirstName = 'Test' AND LastName = 'Agent';
INSERT INTO dbo.Customer (FirstName, LastName) VALUES ('Test', 'Customer');
SELECT FirstName, LastName, Tier FROM dbo.Customer WHERE FirstName = 'Test' AND LastName = 'Customer';
ROLLBACK TRAN;
GO

-- 2. UNIQUE check (valid + duplicate SkillName)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO dbo.Skill (SkillName) VALUES ('French Support');
    PRINT 'UNIQUE valid insert: OK';
    INSERT INTO dbo.Skill (SkillName) VALUES ('Billing');
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    PRINT 'UNIQUE invalid blocked: ' + ERROR_MESSAGE();
END CATCH;
GO

-- 3. CHECK constraint check (valid + invalid ProficiencyLevel & WaitSeconds)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO dbo.AgentSkill (AgentID, SkillID, ProficiencyLevel) VALUES (1, 2, 5);
    PRINT 'CHECK valid insert: OK';
    INSERT INTO dbo.AgentSkill (AgentID, SkillID, ProficiencyLevel) VALUES (1, 3, 9);
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    PRINT 'CHECK invalid blocked: ' + ERROR_MESSAGE();
END CATCH;
GO

-- 4. FOREIGN KEY check (valid + missing AgentID)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO dbo.RoutingDecision (RequestID, AgentID, WaitSeconds) VALUES (1, 1, 12);
    PRINT 'FK valid insert: OK';
    INSERT INTO dbo.RoutingDecision (RequestID, AgentID, WaitSeconds) VALUES (1, 9999, 12);
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    PRINT 'FK invalid blocked: ' + ERROR_MESSAGE();
END CATCH;
GO

-- 5. Confirm nonclustered index exists on Request(RequiredSkillID, Status)
SELECT i.name AS IndexName, i.type_desc, c.name AS ColumnName, ic.key_ordinal
FROM sys.indexes i
JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
WHERE i.object_id = OBJECT_ID('dbo.Request') AND i.name = 'IX_Request_Skill_Status'
ORDER BY ic.key_ordinal;
GO

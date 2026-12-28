-- Sample data for QueueFlowDB (10+ rows per table, 220 Requests)
USE QueueFlowDB;
GO

INSERT INTO dbo.Agent (FirstName, LastName, Status) VALUES
    ('Ananya',  'Rao',     'Available'),
    ('Karthik', 'Menon',   'Available'),
    ('Meera',   'Iyer',    'Busy'),
    ('Vikram',  'Nair',    'Available'),
    ('Priya',   'Sharma',  'Offline'),
    ('Arjun',   'Das',     'Available'),
    ('Divya',   'Krishnan','Busy'),
    ('Rohan',   'Verma',   'Paused'),
    ('Sneha',   'Patel',   'Available'),
    ('Suresh',  'Babu',    'Available'),
    ('Lakshmi', 'Devi',    'Busy'),
    ('Deepak',  'Kumar',   'Available'),
    ('Kavya',   'Reddy',   'Offline'),
    ('Nikhil',  'Joshi',   'Available'),
    ('Pooja',   'Singh',   'Available');
GO

INSERT INTO dbo.Skill (SkillName) VALUES
    ('Billing'),
    ('Technical Support'),
    ('Order Tracking'),
    ('Returns & Refunds'),
    ('VIP Concierge'),
    ('Account Security'),
    ('Payments & UPI'),
    ('Loyalty & Rewards'),
    ('Delivery Escalation'),
    ('General Inquiry');
GO

INSERT INTO dbo.AgentSkill (AgentID, SkillID, ProficiencyLevel) VALUES
    (1, 1, 5), (1, 7, 4),
    (2, 2, 5), (2, 6, 4),
    (3, 3, 4), (3, 9, 5),
    (4, 4, 5), (4, 1, 3),
    (5, 5, 5), (5, 8, 4),
    (6, 2, 4), (6, 10, 5),
    (7, 3, 5), (7, 4, 4),
    (8, 6, 5), (8, 7, 4),
    (9, 5, 4), (9, 1, 4),
    (10, 7, 5), (10, 4, 3),
    (11, 9, 5), (11, 3, 4),
    (12, 10, 4), (12, 2, 3),
    (13, 8, 5), (13, 5, 3),
    (14, 1, 4), (14, 6, 3),
    (15, 2, 5), (15, 9, 4);
GO

INSERT INTO dbo.Customer (FirstName, LastName, Tier) VALUES
    ('Aarav',   'Kapoor',  'VIP'),
    ('Ishita',  'Sen',     'Gold'),
    ('Manish',  'Gupta',   'Standard'),
    ('Neha',    'Bose',    'Silver'),
    ('Pranav',  'Kulkarni','VIP'),
    ('Riya',    'Mehta',   'Gold'),
    ('Siddharth','Chawla', 'Standard'),
    ('Tanvi',   'Desai',   'Silver'),
    ('Varun',   'Pillai',  'Standard'),
    ('Zoya',    'Khan',    'VIP'),
    ('Aditi',   'Mishra',  'Gold'),
    ('Bharat',  'Rao',     'Standard'),
    ('Chitra',  'Nambiar', 'Silver'),
    ('Dev',     'Malhotra','Standard'),
    ('Elena',   'Thomas',  'Gold'),
    ('Farhan',  'Ali',     'Standard'),
    ('Gauri',   'Jain',    'Silver'),
    ('Harsh',   'Vardhan', 'VIP'),
    ('Jaya',    'Subraman','Standard'),
    ('Kiran',   'Prasad',  'Gold');
GO

-- Insert 220 requests across skills, priorities, channels, and statuses
SET NOCOUNT ON;
DECLARE @i INT = 1;
DECLARE @CustID INT, @SkillID INT, @Prio INT, @Chan NVARCHAR(10), @Stat NVARCHAR(20), @RecAt DATETIME2(6);

WHILE @i <= 220
BEGIN
    SET @CustID = ((@i - 1) % 20) + 1;
    SET @SkillID = ((@i - 1) % 10) + 1;
    -- VIP customers (IDs 1, 5, 10, 18) get higher priority values
    SET @Prio = CASE
        WHEN @CustID IN (1, 5, 10, 18) THEN 4 + (@i % 2)
        ELSE @i % 4
    END;
    SET @Chan = CASE WHEN @i % 2 = 0 THEN 'Call' ELSE 'Chat' END;
    SET @Stat = CASE
        WHEN @i <= 180 THEN 'Completed'
        WHEN @i <= 200 THEN 'Assigned'
        WHEN @i <= 212 THEN 'Queued'
        ELSE 'Escalated'
    END;
    SET @RecAt = DATEADD(MINUTE, -(220 - @i) * 3, SYSUTCDATETIME());

    INSERT INTO dbo.Request (CustomerID, RequiredSkillID, Priority, Channel, ReceivedAt, Status)
    VALUES (@CustID, @SkillID, @Prio, @Chan, @RecAt, @Stat);

    SET @i += 1;
END;
GO

-- Create 200 routing decisions for the Completed and Assigned requests (1..200)
DECLARE @r INT = 1;
DECLARE @AgentID INT, @WaitSec INT, @ReqTime DATETIME2(6);

WHILE @r <= 200
BEGIN
    SET @AgentID = ((@r - 1) % 15) + 1;
    SET @WaitSec = 5 + ((@r * 13) % 180);
    SELECT @ReqTime = ReceivedAt FROM dbo.Request WHERE RequestID = @r;

    INSERT INTO dbo.RoutingDecision (RequestID, AgentID, RoutedAt, WaitSeconds)
    VALUES (@r, @AgentID, DATEADD(SECOND, @WaitSec, @ReqTime), @WaitSec);

    SET @r += 1;
END;
SET NOCOUNT OFF;
GO

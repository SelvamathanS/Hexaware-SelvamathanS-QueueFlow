-- QueueFlowDB schema (SQL Server 2025)

IF DB_ID(N'QueueFlowDB') IS NULL
    CREATE DATABASE QueueFlowDB;
GO

USE QueueFlowDB;
GO

-- drop children before parents so re-running works cleanly
DROP TABLE IF EXISTS dbo.RoutingDecision;
DROP TABLE IF EXISTS dbo.Request;
DROP TABLE IF EXISTS dbo.AgentSkill;
DROP TABLE IF EXISTS dbo.Customer;
DROP TABLE IF EXISTS dbo.Skill;
DROP TABLE IF EXISTS dbo.Agent;
GO

CREATE TABLE dbo.Agent (
    AgentID     INT           IDENTITY(1,1) NOT NULL,
    FirstName   NVARCHAR(50)  NOT NULL,
    LastName    NVARCHAR(50)  NOT NULL,
    Status      NVARCHAR(20)  NOT NULL CONSTRAINT DF_Agent_Status DEFAULT ('Offline'),
    CONSTRAINT PK_Agent PRIMARY KEY (AgentID),
    CONSTRAINT CK_Agent_Status CHECK (Status IN ('Available', 'Busy', 'Offline', 'Paused'))
);
GO

CREATE TABLE dbo.Skill (
    SkillID     INT           IDENTITY(1,1) NOT NULL,
    SkillName   NVARCHAR(50)  NOT NULL,
    CONSTRAINT PK_Skill PRIMARY KEY (SkillID),
    CONSTRAINT UQ_Skill_SkillName UNIQUE (SkillName)
);
GO

CREATE TABLE dbo.AgentSkill (
    AgentSkillID      INT  IDENTITY(1,1) NOT NULL,
    AgentID           INT  NOT NULL,
    SkillID           INT  NOT NULL,
    ProficiencyLevel  INT  NOT NULL,
    CONSTRAINT PK_AgentSkill PRIMARY KEY (AgentSkillID),
    CONSTRAINT FK_AgentSkill_Agent FOREIGN KEY (AgentID) REFERENCES dbo.Agent(AgentID),
    CONSTRAINT FK_AgentSkill_Skill FOREIGN KEY (SkillID) REFERENCES dbo.Skill(SkillID),
    CONSTRAINT UQ_AgentSkill_Pair UNIQUE (AgentID, SkillID),
    CONSTRAINT CK_AgentSkill_Proficiency CHECK (ProficiencyLevel BETWEEN 1 AND 5)
);
GO

CREATE TABLE dbo.Customer (
    CustomerID  INT           IDENTITY(1,1) NOT NULL,
    FirstName   NVARCHAR(50)  NOT NULL,
    LastName    NVARCHAR(50)  NOT NULL,
    Tier        NVARCHAR(20)  NOT NULL CONSTRAINT DF_Customer_Tier DEFAULT ('Standard'),
    CONSTRAINT PK_Customer PRIMARY KEY (CustomerID),
    CONSTRAINT CK_Customer_Tier CHECK (Tier IN ('Standard', 'Silver', 'Gold', 'VIP'))
);
GO

CREATE TABLE dbo.Request (
    RequestID        BIGINT        IDENTITY(1,1) NOT NULL,
    CustomerID       INT           NOT NULL,
    RequiredSkillID  INT           NOT NULL,
    Priority         INT           NOT NULL CONSTRAINT DF_Request_Priority DEFAULT (0),
    Channel          NVARCHAR(10)  NOT NULL,
    ReceivedAt       DATETIME2(6)  NOT NULL CONSTRAINT DF_Request_ReceivedAt DEFAULT (SYSUTCDATETIME()),
    Status           NVARCHAR(20)  NOT NULL CONSTRAINT DF_Request_Status DEFAULT ('Queued'),
    CONSTRAINT PK_Request PRIMARY KEY (RequestID),
    CONSTRAINT FK_Request_Customer FOREIGN KEY (CustomerID) REFERENCES dbo.Customer(CustomerID),
    CONSTRAINT FK_Request_Skill FOREIGN KEY (RequiredSkillID) REFERENCES dbo.Skill(SkillID),
    CONSTRAINT CK_Request_Priority CHECK (Priority BETWEEN 0 AND 5),
    CONSTRAINT CK_Request_Channel CHECK (Channel IN ('Call', 'Chat')),
    CONSTRAINT CK_Request_Status CHECK (Status IN ('Queued', 'Assigned', 'Completed', 'Escalated', 'Cancelled'))
);
GO

-- speeds up queue depth and routing lookups by skill + status
CREATE NONCLUSTERED INDEX IX_Request_Skill_Status
    ON dbo.Request (RequiredSkillID, Status)
    INCLUDE (Priority, ReceivedAt);
GO

CREATE TABLE dbo.RoutingDecision (
    DecisionID   BIGINT        IDENTITY(1,1) NOT NULL,
    RequestID    BIGINT        NOT NULL,
    AgentID      INT           NOT NULL,
    RoutedAt     DATETIME2(6)  NOT NULL CONSTRAINT DF_RoutingDecision_RoutedAt DEFAULT (SYSUTCDATETIME()),
    WaitSeconds  INT           NOT NULL,
    CONSTRAINT PK_RoutingDecision PRIMARY KEY (DecisionID),
    CONSTRAINT FK_RoutingDecision_Request FOREIGN KEY (RequestID) REFERENCES dbo.Request(RequestID),
    CONSTRAINT FK_RoutingDecision_Agent FOREIGN KEY (AgentID) REFERENCES dbo.Agent(AgentID),
    CONSTRAINT CK_RoutingDecision_WaitSeconds CHECK (WaitSeconds >= 0)
);
GO

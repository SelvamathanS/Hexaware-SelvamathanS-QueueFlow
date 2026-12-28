# QueueFlowDB ER Diagram

```mermaid
erDiagram
    AGENT ||--o{ AGENTSKILL : "has"
    SKILL ||--o{ AGENTSKILL : "assigned to"
    CUSTOMER ||--o{ REQUEST : "submits"
    SKILL ||--o{ REQUEST : "requires"
    REQUEST ||--o{ ROUTINGDECISION : "routed via"
    AGENT ||--o{ ROUTINGDECISION : "handles"

    AGENT {
        int AgentID PK
        nvarchar FirstName
        nvarchar LastName
        nvarchar Status "default 'Offline'"
    }

    SKILL {
        int SkillID PK
        nvarchar SkillName UK
    }

    AGENTSKILL {
        int AgentSkillID PK
        int AgentID FK
        int SkillID FK
        int ProficiencyLevel "1 to 5"
    }

    CUSTOMER {
        int CustomerID PK
        nvarchar FirstName
        nvarchar LastName
        nvarchar Tier "default 'Standard'"
    }

    REQUEST {
        bigint RequestID PK
        int CustomerID FK
        int RequiredSkillID FK
        int Priority "default 0 (0-5)"
        nvarchar Channel "Call | Chat"
        datetime2 ReceivedAt "microseconds"
        nvarchar Status "default 'Queued'"
    }

    ROUTINGDECISION {
        bigint DecisionID PK
        bigint RequestID FK
        int AgentID FK
        datetime2 RoutedAt "microseconds"
        int WaitSeconds ">= 0"
    }
```

## Relationships Summary
- `AgentSkill` → `Agent` (Many-to-One via `AgentID`)
- `AgentSkill` → `Skill` (Many-to-One via `SkillID`)
- `Request` → `Customer` (Many-to-One via `CustomerID`)
- `Request` → `Skill` (Many-to-One via `RequiredSkillID`)
- `RoutingDecision` → `Request` (Many-to-One via `RequestID`)
- `RoutingDecision` → `Agent` (Many-to-One via `AgentID`)



dbdiagram.io format:
// QueueFlowDB ER Diagram

Table AGENT {
  AgentID int [pk]
  FirstName nvarchar
  LastName nvarchar
  Status nvarchar [default: 'Offline']
}

Table SKILL {
  SkillID int [pk]
  SkillName nvarchar [unique]
}

Table AGENTSKILL {
  AgentSkillID int [pk]
  AgentID int
  SkillID int
  ProficiencyLevel int [note: 'Allowed values: 1 to 5']
}

Table CUSTOMER {
  CustomerID int [pk]
  FirstName nvarchar
  LastName nvarchar
  Tier nvarchar [default: 'Standard']
}

Table REQUEST {
  RequestID bigint [pk]
  CustomerID int
  RequiredSkillID int
  Priority int [default: 0, note: 'Allowed values: 0 to 5']
  Channel nvarchar [note: 'Call or Chat']
  ReceivedAt datetime2(6) [note: 'Microsecond precision']
  Status nvarchar [default: 'Queued']
}

Table ROUTINGDECISION {
  DecisionID bigint [pk]
  RequestID bigint
  AgentID int
  RoutedAt datetime2(6) [note: 'Microsecond precision']
  WaitSeconds int [note: 'Must be greater than or equal to 0']
}

// Relationships

Ref: AGENTSKILL.AgentID > AGENT.AgentID
Ref: AGENTSKILL.SkillID > SKILL.SkillID

Ref: REQUEST.CustomerID > CUSTOMER.CustomerID
Ref: REQUEST.RequiredSkillID > SKILL.SkillID

Ref: ROUTINGDECISION.RequestID > REQUEST.RequestID
Ref: ROUTINGDECISION.AgentID > AGENT.AgentID
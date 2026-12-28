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

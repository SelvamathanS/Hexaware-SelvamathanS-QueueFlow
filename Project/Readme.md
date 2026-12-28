# QueueFlow - Contact Center Queue & Live Agent Routing

Console-based Python + SQL Server 2025 project for Helios Customer Experience.

## Progress
- **Sprint 1 (Done):** Project folder setup, ER diagram, `QueueFlowDB` schema, sample data (220 requests, 200 routing decisions), constraint verification, and live SQL Server 2025 output.
- Sprint 2 (Next): Entity classes and `Request` / `CallRequest` / `ChatRequest` polymorphism.
- Sprint 3: `IQueueFlowService`, custom exceptions, analytics, and real-time console simulation.
- Sprint 4: `pyodbc` DB connectivity, `QueueFlowServiceImpl`, live dashboard, and 25+ unit tests.

## Folder Structure

```text
Project/
├── sql/          # er_diagram.md, schema.sql, seed_data.sql, verify_schema.sql, sprint1_output.txt, ER Diagram - dbdiagram.io.png
├── entity/       # Sprint 2
├── dao/          # Sprint 3 & 4
├── exception/    # Sprint 3
├── util/         # Sprint 4
├── main/         # Sprint 4
└── tests/        # Sprint 4
```

## Running Sprint 1 (SQL Server 2025)

```powershell
sqlcmd -S localhost -E -C -i "Project/sql/schema.sql"
sqlcmd -S localhost -E -C -i "Project/sql/seed_data.sql"
sqlcmd -S localhost -E -C -i "Project/sql/verify_schema.sql"
```

See [er_diagram.md](sql/er_diagram.md), [ER Diagram - dbdiagram.io.png](sql/ER%20Diagram%20-%20dbdiagram.io.png), and [sprint1_output.txt](sql/sprint1_output.txt).

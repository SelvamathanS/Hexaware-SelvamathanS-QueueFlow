# Day 5 – Set 3: Hospital Patient Records and Clinical Notes

## 1. Normalisation to 3NF

Original columns: `(patient, address, doctor, department, visit_date, diagnosis, prescription, bill_amount, notes)`

1. **Separate `Patients`:** Name and address repeat on every visit, so store them once in `Patients`.
2. **Separate `Departments` and `Doctors`:** Removes the transitive dependency `doctor_id -> department_id -> dept_name, floor_number`.
3. **Create `Visits`:** Tracks each visit (`patient_id`, `doctor_id`, `visit_date`, `diagnosis`, `prescription`, `visit_status`).
4. **Separate `Billing` (renamed to `Invoices`):** Billing status changes separately from the visit. A `UNIQUE` FK on `visit_id` keeps it 1:1.
5. **Move `notes` to MongoDB:** Outpatient SOAP notes and discharge summaries have different structures, so they fit `clinical_notes` better than nullable SQL columns.

## 2. ER Diagram

```mermaid
erDiagram
    DEPARTMENTS ||--o{ DOCTORS : "houses"
    PATIENTS    ||--o{ VISITS  : "attends"
    DOCTORS     ||--o{ VISITS  : "conducts"
    VISITS      ||--|| INVOICES : "billed by"

    DEPARTMENTS {
        int department_id PK
        nvarchar dept_name UK
        int floor_number
        varchar phone_ext
    }
    DOCTORS {
        int doctor_id PK
        varchar doctor_code UK
        nvarchar full_name
        nvarchar specialty
        int department_id FK
    }
    PATIENTS {
        int patient_id PK
        varchar mrn UK
        nvarchar full_name
        date date_of_birth
        varchar phone
        nvarchar address
        varchar insurance_id
    }
    VISITS {
        int visit_id PK
        int patient_id FK
        int doctor_id FK
        date visit_date
        nvarchar diagnosis
        nvarchar prescription
        varchar visit_status
    }
    INVOICES {
        int bill_id PK
        int visit_id UK, FK
        decimal bill_amount
        varchar bill_status
        date issued_date
    }
```

## 3. Effect of `ALTER TABLE` / `sp_rename`

| Statement | Effect |
| --- | --- |
| `ALTER TABLE dbo.Patients ADD insurance_id VARCHAR(30) NULL;` | Adds nullable `insurance_id` column; existing rows get `NULL`. |
| `EXEC sp_rename N'dbo.Billing', N'Invoices';` | Renames table to `dbo.Invoices` keeping all rows, keys, and constraints. |
| `ALTER TABLE dbo.Visits DROP CONSTRAINT CK_Visits_DiagnosisMinLen;` | Removes only the diagnosis length check; other checks and FKs stay active. |

## 4. Assumptions

1. **One primary doctor per visit:** Multi-doctor referrals are logged as separate visits.
2. **One invoice per visit:** `UQ_Billing_VisitId` enforces a 1:1 link between `Visits` and `Invoices`.
3. **One department per doctor:** Each doctor belongs to a single home department.

# Day 5 – Set 3: Hospital Patient Records and Clinical Notes (`notes.md`)

## 1. Step-by-Step Normalisation to 3NF

Original wide sheet: `(patient, address, doctor, department, visit_date, diagnosis, prescription, bill_amount, notes)`

1. **Step 1 – Separate `Patients`:** Patient name and home address repeat on every visit. Moving them into `Patients(patient_id, mrn, full_name, date_of_birth, phone, address)` eliminates update anomalies when a patient moves house.
2. **Step 2 – Separate `Departments` and `Doctors`:** A doctor belongs to one department (`doctor_id -> department_id -> dept_name, floor_number`). Splitting them into two tables removes the transitive dependency and stops department info from being duplicated across doctors and visits.
3. **Step 3 – Create `Visits`:** Holds the atomic outpatient/inpatient encounter (`patient_id`, `doctor_id`, `visit_date`, `diagnosis`, `prescription`, `visit_status`).
4. **Step 4 – Separate `Billing` (renamed to `Invoices`):** Billing lifecycle (`bill_amount`, `bill_status`, `issued_date`) evolves independently of clinical visit completion (e.g., `Open` -> `InsurancePending` -> `Paid`). Giving `Invoices` a `UNIQUE` FK `visit_id` models a clean 1:1 relationship with `Visits`.
5. **Step 5 – Offload `notes` to MongoDB:** Unstructured clinical notes vary wildly between outpatient SOAP narratives and inpatient discharge summaries, so they move into the `clinical_notes` MongoDB collection instead of wide nullable SQL columns.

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

## 3. Documented Effect of Each `ALTER TABLE` / `sp_rename` Operation

| Statement in `schema.sql` | Effect on Schema & Data |
| --- | --- |
| `ALTER TABLE dbo.Patients ADD insurance_id VARCHAR(30) NULL;` | Appends a nullable `insurance_id` column to `dbo.Patients`; existing rows (if any) receive `NULL` with zero downtime. |
| `EXEC sp_rename N'dbo.Billing', N'Invoices';` | Renames table metadata from `dbo.Billing` to `dbo.Invoices` while keeping all existing columns, keys, constraints, and row data intact. Subsequent DML must reference `dbo.Invoices`. |
| `ALTER TABLE dbo.Visits DROP CONSTRAINT CK_Visits_DiagnosisMinLen;` | Removes only the temporary `CHECK (LEN(diagnosis) >= 3)` rule; all other constraints (`CK_Visits_ValidDate`, `CK_Visits_Status`, FKs) remain enforced. |

## 4. Three Assumptions Made

1. **One primary doctor per visit:** Each `Visits` row records a single attending `doctor_id`; multi-specialist referrals are represented as separate visits.
2. **One invoice per visit:** Each visit generates at most one consolidated invoice (`UQ_Billing_VisitId` enforces 1:1 between `Visits` and `Invoices`).
3. **Single home department per doctor:** Every doctor is permanently assigned to one primary department; cross-department clinics are outside this schema's scope.

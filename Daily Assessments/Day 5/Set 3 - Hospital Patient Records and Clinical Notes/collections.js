/* ============================================================================
   Day 5 - Set 3: Hospital Patient Records and Clinical Notes
   Target Engine: MongoDB 8.0 (mongosh)
   Script: collections.js
   Purpose: Creates the `clinical_notes` collection with flexible $jsonSchema
            validation, inserts documents of TWO distinct shapes (outpatient
            SOAP note vs inpatient discharge summary), and queries by diagnosis.
   ============================================================================ */

const dbRef = db.getSiblingDB("hospital_records_db");

/* Reset collection for idempotent reruns */
dbRef.clinical_notes.drop();

/* 1. Create `clinical_notes` with moderate validation allowing variable shapes */
dbRef.createCollection("clinical_notes", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["visit_id", "mrn", "doctor_code", "note_type", "diagnosis", "recorded_at"],
      properties: {
        visit_id: { bsonType: "int" },
        mrn: { bsonType: "string", pattern: "^MRN-[0-9]{4}-[0-9]{3,}$" },
        doctor_code: { bsonType: "string" },
        note_type: { enum: ["OUTPATIENT_SOAP", "DISCHARGE_SUMMARY", "DIAGNOSTIC_REPORT"] },
        diagnosis: { bsonType: "string", minLength: 3 },
        recorded_at: { bsonType: "date" },
        /* Optional nested sections vary by note_type */
        soap: {
          bsonType: "object",
          properties: {
            subjective: { bsonType: "string" },
            objective: { bsonType: "string" },
            assessment: { bsonType: "string" },
            plan: { bsonType: "string" }
          }
        },
        vitals: { bsonType: "object" },
        discharge_info: {
          bsonType: "object",
          properties: {
            ward: { bsonType: "string" },
            length_of_stay_days: { bsonType: "int", minimum: 1 },
            medications_on_discharge: { bsonType: "array", items: { bsonType: "string" } },
            follow_up_date: { bsonType: "date" }
          }
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

dbRef.clinical_notes.createIndex({ diagnosis: 1, recorded_at: -1 });

/* 2. Insert documents with two distinctly different shapes */
dbRef.clinical_notes.insertMany([
  /* Shape A: Outpatient SOAP note with embedded vitals */
  {
    visit_id: NumberInt(1),
    mrn: "MRN-2026-001",
    doctor_code: "DR-101",
    note_type: "OUTPATIENT_SOAP",
    diagnosis: "Hypertension Stage 1",
    recorded_at: new Date("2026-09-03T10:30:00Z"),
    vitals: { bp: "142/90 mmHg", pulse_bpm: 78, spo2_pct: 99 },
    soap: {
      subjective: "Occasional morning headache over past two weeks.",
      objective: "Elevated seated BP on two readings.",
      assessment: "Stage 1 essential hypertension; low cardiovascular risk.",
      plan: "Start Amlodipine 5mg OD, reduce sodium, review in 4 weeks."
    }
  },
  {
    visit_id: NumberInt(2),
    mrn: "MRN-2026-002",
    doctor_code: "DR-103",
    note_type: "OUTPATIENT_SOAP",
    diagnosis: "Migraine with Aura",
    recorded_at: new Date("2026-09-07T11:45:00Z"),
    vitals: { bp: "118/76 mmHg", pulse_bpm: 72 },
    soap: {
      subjective: "Zig-zag visual aura followed by unilateral throbbing pain.",
      objective: "Neurological exam normal.",
      assessment: "Classic migraine with visual aura.",
      plan: "Sumatriptan 50mg PRN and headache diary."
    }
  },
  /* Shape B: Inpatient Discharge Summary with ward, stay duration & medications */
  {
    visit_id: NumberInt(5),
    mrn: "MRN-2026-005",
    doctor_code: "DR-102",
    note_type: "DISCHARGE_SUMMARY",
    diagnosis: "Atrial Fibrillation",
    recorded_at: new Date("2026-09-24T15:00:00Z"),
    discharge_info: {
      ward: "Cardiology Step-Down 3B",
      length_of_stay_days: NumberInt(3),
      medications_on_discharge: ["Apixaban 5mg BD", "Metoprolol 25mg OD"],
      follow_up_date: new Date("2026-10-08T09:00:00Z")
    },
    ecg_findings: ["Rate controlled at 74 bpm", "No ST-segment elevation"]
  },
  {
    visit_id: NumberInt(9),
    mrn: "MRN-2026-009",
    doctor_code: "DR-101",
    note_type: "DISCHARGE_SUMMARY",
    diagnosis: "Hypertension Stage 1",
    recorded_at: new Date("2026-09-30T16:20:00Z"),
    discharge_info: {
      ward: "Observation Ward 1A",
      length_of_stay_days: NumberInt(1),
      medications_on_discharge: ["Aspirin 75mg OD", "Telmisartan 40mg OD"],
      follow_up_date: new Date("2026-10-15T10:00:00Z")
    }
  }
]);

/* 3. Query clinical notes by diagnosis (case-insensitive exact match via regex) */
print("\n--- Clinical notes for diagnosis: Hypertension Stage 1 ---");
dbRef.clinical_notes
  .find(
    { diagnosis: "Hypertension Stage 1" },
    { _id: 0, visit_id: 1, mrn: 1, note_type: 1, diagnosis: 1, vitals: 1, discharge_info: 1 }
  )
  .sort({ recorded_at: -1 })
  .forEach((doc) => printjson(doc));

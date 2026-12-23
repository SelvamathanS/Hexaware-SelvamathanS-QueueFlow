// Day 9 Set 2: MongoDB unresolved complaints view

const dbRef = db.getSiblingDB("day9_insurance_renewal");

dbRef.vw_unresolved_complaints.drop();
dbRef.customer_communications.drop();

dbRef.customer_communications.insertMany([
  { commId: 1,  policyNumber: "POL-2026-001", customer: "Senthil Nathan",  type: "Inquiry",   status: "Resolved",    priority: "Low",    subject: "NCB calculation clarification", createdAt: new Date("2026-12-10T09:00:00Z") },
  { commId: 2,  policyNumber: "POL-2026-002", customer: "Lakshmi Devi",    type: "Complaint", status: "Open",        priority: "High",   subject: "Pending motor claim delayed",   createdAt: new Date("2026-12-14T11:20:00Z") },
  { commId: 3,  policyNumber: "POL-2026-003", customer: "Ramesh Krishnan", type: "Complaint", status: "In Progress", priority: "Medium", subject: "Incorrect address on draft",    createdAt: new Date("2026-12-15T14:15:00Z") },
  { commId: 4,  policyNumber: "POL-2026-004", customer: "Sneha Menon",     type: "Complaint", status: "Resolved",    priority: "Low",    subject: "Receipt email not received",    createdAt: new Date("2026-12-08T10:30:00Z") },
  { commId: 5,  policyNumber: "POL-2026-005", customer: "Harish Balaji",   type: "Inquiry",   status: "Open",        priority: "Low",    subject: "Add nominee request",           createdAt: new Date("2026-12-19T08:45:00Z") },
  { commId: 6,  policyNumber: "POL-2026-006", customer: "Kavitha Rajan",   type: "Complaint", status: "Open",        priority: "High",   subject: "Lapsed notice dispute",         createdAt: new Date("2026-12-16T16:10:00Z") },
  { commId: 7,  policyNumber: "POL-2026-007", customer: "Prakash Nair",    type: "Complaint", status: "In Progress", priority: "High",   subject: "Auto-debit failure reversal",   createdAt: new Date("2026-12-18T12:00:00Z") },
  { commId: 8,  policyNumber: "POL-2026-008", customer: "Nandini Rao",     type: "Inquiry",   status: "Closed",      priority: "Low",    subject: "Grace period policy rules",     createdAt: new Date("2026-12-05T15:30:00Z") },
  { commId: 9,  policyNumber: "POL-2026-009", customer: "Senthil Nathan",  type: "Complaint", status: "Closed",      priority: "Medium", subject: "Portal login lockout",          createdAt: new Date("2026-12-03T13:05:00Z") },
  { commId: 10, policyNumber: "POL-2026-010", customer: "Lakshmi Devi",    type: "Complaint", status: "Open",        priority: "Medium", subject: "Renewal quote mismatch",        createdAt: new Date("2026-12-20T09:50:00Z") },
  { commId: 11, policyNumber: "POL-2026-001", customer: "Senthil Nathan",  type: "Inquiry",   status: "Resolved",    priority: "Low",    subject: "Tax certificate download",      createdAt: new Date("2026-12-11T17:25:00Z") },
  { commId: 12, policyNumber: "POL-2026-003", customer: "Ramesh Krishnan", type: "Complaint", status: "Resolved",    priority: "Medium", subject: "Agent callback delay",          createdAt: new Date("2026-12-07T10:10:00Z") }
]);

dbRef.createView("vw_unresolved_complaints", "customer_communications", [
  {
    $match: {
      type: "Complaint",
      status: { $in: ["Open", "In Progress"] }
    }
  },
  {
    $project: {
      _id: 0,
      commId: 1,
      policyNumber: 1,
      customer: 1,
      status: 1,
      priority: 1,
      subject: 1,
      createdAt: 1
    }
  },
  { $sort: { createdAt: 1 } }
]);

print("vw_unresolved_complaints:");
printjson(dbRef.vw_unresolved_complaints.find().toArray());

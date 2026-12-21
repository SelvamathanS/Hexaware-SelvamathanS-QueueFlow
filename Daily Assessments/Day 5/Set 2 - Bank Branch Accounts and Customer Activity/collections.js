/* ============================================================================
   Day 5 - Set 2: Bank Branch Accounts and Customer Activity
   Target Engine: MongoDB 8.0 (mongosh)
   Script: collections.js
   Purpose: Creates a capped collection `customer_activity_logs`, inserts 20
            activity documents, and queries the last 5 login events for one
            customer.
   ============================================================================ */

const dbRef = db.getSiblingDB("bank_branch_db");

/* Reset capped collection for idempotent reruns */
dbRef.customer_activity_logs.drop();

/* 1. Create capped collection (1 MB max size, max 500 documents) */
dbRef.createCollection("customer_activity_logs", {
  capped: true,
  size: 1048576,
  max: 500
});

/* Index to support fast per-customer, per-event-type reverse-chronological lookup */
dbRef.customer_activity_logs.createIndex({ customer_code: 1, event_type: 1, event_time: -1 });

/* 2. Insert 20 activity log documents across multiple customers & event types */
dbRef.customer_activity_logs.insertMany([
  { customer_code: "C-5001", event_type: "LOGIN",    channel: "Mobile", ip: "103.21.45.10", status: "SUCCESS", event_time: new Date("2026-10-01T08:05:00Z") },
  { customer_code: "C-5001", event_type: "BALANCE",  channel: "Mobile", ip: "103.21.45.10", status: "SUCCESS", event_time: new Date("2026-10-01T08:06:15Z") },
  { customer_code: "C-5002", event_type: "LOGIN",    channel: "Web",    ip: "49.36.120.22", status: "SUCCESS", event_time: new Date("2026-10-02T09:10:00Z") },
  { customer_code: "C-5001", event_type: "LOGIN",    channel: "Web",    ip: "103.21.45.14", status: "FAILED",  reason: "INVALID_OTP", event_time: new Date("2026-10-03T10:15:00Z") },
  { customer_code: "C-5001", event_type: "LOGIN",    channel: "Web",    ip: "103.21.45.14", status: "SUCCESS", event_time: new Date("2026-10-03T10:16:30Z") },
  { customer_code: "C-5003", event_type: "TRANSFER", channel: "Web",    ip: "14.139.88.5",  status: "SUCCESS", amount: 15000, event_time: new Date("2026-10-04T11:20:00Z") },
  { customer_code: "C-5001", event_type: "LOGIN",    channel: "Mobile", ip: "103.21.45.18", status: "SUCCESS", event_time: new Date("2026-10-05T07:45:00Z") },
  { customer_code: "C-5004", event_type: "LOGIN",    channel: "Mobile", ip: "27.59.102.9",  status: "SUCCESS", event_time: new Date("2026-10-05T13:12:00Z") },
  { customer_code: "C-5001", event_type: "TRANSFER", channel: "Mobile", ip: "103.21.45.18", status: "SUCCESS", amount: 2500,  event_time: new Date("2026-10-05T13:40:00Z") },
  { customer_code: "C-5002", event_type: "LOGOUT",   channel: "Web",    ip: "49.36.120.22", status: "SUCCESS", event_time: new Date("2026-10-06T09:50:00Z") },
  { customer_code: "C-5001", event_type: "LOGIN",    channel: "ATM",    ip: "10.0.4.12",    status: "SUCCESS", branch_code: "BR-CHN-01", event_time: new Date("2026-10-07T18:00:00Z") },
  { customer_code: "C-5005", event_type: "LOGIN",    channel: "Web",    ip: "122.172.81.4", status: "SUCCESS", event_time: new Date("2026-10-08T10:05:00Z") },
  { customer_code: "C-5001", event_type: "LOGOUT",   channel: "ATM",    ip: "10.0.4.12",    status: "SUCCESS", event_time: new Date("2026-10-08T10:07:00Z") },
  { customer_code: "C-5001", event_type: "LOGIN",    channel: "Mobile", ip: "103.21.45.21", status: "SUCCESS", event_time: new Date("2026-10-09T08:30:00Z") },
  { customer_code: "C-5006", event_type: "LOGIN",    channel: "Mobile", ip: "106.215.44.8", status: "SUCCESS", event_time: new Date("2026-10-10T14:20:00Z") },
  { customer_code: "C-5001", event_type: "STATEMENT",channel: "Web",    ip: "103.21.45.25", status: "SUCCESS", month: "2026-09", event_time: new Date("2026-10-11T11:10:00Z") },
  { customer_code: "C-5001", event_type: "LOGIN",    channel: "Web",    ip: "103.21.45.25", status: "SUCCESS", event_time: new Date("2026-10-12T09:00:00Z") },
  { customer_code: "C-5003", event_type: "LOGIN",    channel: "Mobile", ip: "14.139.88.7",  status: "SUCCESS", event_time: new Date("2026-10-12T16:40:00Z") },
  { customer_code: "C-5001", event_type: "LOGIN",    channel: "Mobile", ip: "103.21.45.29", status: "SUCCESS", event_time: new Date("2026-10-13T20:15:00Z") },
  { customer_code: "C-5001", event_type: "LOGIN",    channel: "Web",    ip: "103.21.45.30", status: "SUCCESS", event_time: new Date("2026-10-14T07:55:00Z") }
]);

print("Total documents in capped collection:", dbRef.customer_activity_logs.countDocuments());

/* 3. Query the last 5 login events for customer C-5001 */
print("\n--- Last 5 LOGIN events for C-5001 ---");
dbRef.customer_activity_logs
  .find(
    { customer_code: "C-5001", event_type: "LOGIN" },
    { _id: 0, customer_code: 1, channel: 1, ip: 1, status: 1, event_time: 1 }
  )
  .sort({ event_time: -1 })
  .limit(5)
  .forEach((doc) => printjson(doc));

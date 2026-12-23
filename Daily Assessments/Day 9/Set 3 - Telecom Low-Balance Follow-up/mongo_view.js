// Day 9 Set 3: MongoDB unread notification counts per subscriber view

const dbRef = db.getSiblingDB("day9_telecom_balance");

dbRef.vw_unread_counts_per_subscriber.drop();
dbRef.notification_log.drop();

dbRef.notification_log.insertMany([
  { subscriberId: 1,  mobileNumber: "9800000001", channel: "SMS",  message: "Balance below Rs. 50", read: false, sentAt: new Date("2026-12-19T08:00:00Z") },
  { subscriberId: 1,  mobileNumber: "9800000001", channel: "Push", message: "Recharge 199 offer",   read: false, sentAt: new Date("2026-12-20T10:15:00Z") },
  { subscriberId: 1,  mobileNumber: "9800000001", channel: "SMS",  message: "Validity expires soon",read: false, sentAt: new Date("2026-12-22T09:30:00Z") },
  { subscriberId: 1,  mobileNumber: "9800000001", channel: "App",  message: "Last recharge receipt",read: true,  sentAt: new Date("2026-12-18T14:00:00Z") },
  { subscriberId: 2,  mobileNumber: "9800000002", channel: "SMS",  message: "Balance below Rs. 50", read: false, sentAt: new Date("2026-12-21T07:45:00Z") },
  { subscriberId: 2,  mobileNumber: "9800000002", channel: "App",  message: "Data pack 50% used",   read: true,  sentAt: new Date("2026-12-20T12:20:00Z") },
  { subscriberId: 4,  mobileNumber: "9800000004", channel: "SMS",  message: "Balance below Rs. 50", read: false, sentAt: new Date("2026-12-19T16:10:00Z") },
  { subscriberId: 4,  mobileNumber: "9800000004", channel: "Push", message: "Bonus data expiring",  read: false, sentAt: new Date("2026-12-21T18:05:00Z") },
  { subscriberId: 5,  mobileNumber: "9800000005", channel: "App",  message: "Recharge confirmation",read: true,  sentAt: new Date("2026-12-20T09:00:00Z") },
  { subscriberId: 5,  mobileNumber: "9800000005", channel: "SMS",  message: "Weekend roaming pack", read: true,  sentAt: new Date("2026-12-21T11:30:00Z") },
  { subscriberId: 8,  mobileNumber: "9800000008", channel: "SMS",  message: "Balance below Rs. 50", read: false, sentAt: new Date("2026-12-18T06:50:00Z") },
  { subscriberId: 8,  mobileNumber: "9800000008", channel: "Push", message: "Plan reminder",        read: false, sentAt: new Date("2026-12-20T15:00:00Z") },
  { subscriberId: 8,  mobileNumber: "9800000008", channel: "SMS",  message: "Urgent low balance",   read: false, sentAt: new Date("2026-12-22T08:10:00Z") },
  { subscriberId: 8,  mobileNumber: "9800000008", channel: "App",  message: "Top-up cashback",      read: false, sentAt: new Date("2026-12-23T07:00:00Z") },
  { subscriberId: 10, mobileNumber: "9800000010", channel: "SMS",  message: "Legacy plan retired",  read: false, sentAt: new Date("2026-12-17T10:00:00Z") },
  { subscriberId: 10, mobileNumber: "9800000010", channel: "App",  message: "Switch to Value 399",  read: true,  sentAt: new Date("2026-12-19T13:40:00Z") }
]);

dbRef.createView("vw_unread_counts_per_subscriber", "notification_log", [
  { $match: { read: false } },
  {
    $group: {
      _id: { subscriberId: "$subscriberId", mobileNumber: "$mobileNumber" },
      unreadCount: { $sum: 1 },
      latestAlert: { $max: "$sentAt" }
    }
  },
  {
    $project: {
      _id: 0,
      subscriberId: "$_id.subscriberId",
      mobileNumber: "$_id.mobileNumber",
      unreadCount: 1,
      latestAlert: 1
    }
  },
  { $sort: { unreadCount: -1, subscriberId: 1 } }
]);

print("vw_unread_counts_per_subscriber:");
printjson(dbRef.vw_unread_counts_per_subscriber.find().toArray());

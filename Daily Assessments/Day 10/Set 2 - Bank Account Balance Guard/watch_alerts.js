// Day 10 Set 2: MongoDB change stream listener for fraud alerts
// Requires a MongoDB replica set (or mongos).

const targetDb = db.getSiblingDB("day10_bank_guard");
const fraudAlerts = targetDb.getCollection("fraud_alerts");

const pipeline = [
  { $match: { operationType: "insert" } }
];

print("Watching day10_bank_guard.fraud_alerts for new alerts (Ctrl+C to stop)...");

const changeStream = fraudAlerts.watch(pipeline);

try {
  while (changeStream.hasNext()) {
    const event = changeStream.next();
    const alert = event.fullDocument || {};
    print(
      `[FRAUD ALERT] id=${event.documentKey._id} account=${alert.account_id} ` +
      `reason=${alert.reason} amount=${alert.amount} at=${event.wallTime}`
    );
  }
} finally {
  changeStream.close();
}

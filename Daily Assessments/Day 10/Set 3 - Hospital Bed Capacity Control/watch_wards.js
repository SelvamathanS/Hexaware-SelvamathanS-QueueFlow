// Day 10 Set 3: MongoDB change stream listener for critical ward alerts
// Requires a MongoDB replica set (or mongos).

const targetDb = db.getSiblingDB("day10_hospital_beds");
const wardAlerts = targetDb.getCollection("ward_alerts");

const pipeline = [
  {
    $match: {
      operationType: "insert",
      "fullDocument.severity": "critical"
    }
  }
];

print("Watching day10_hospital_beds.ward_alerts for critical alerts (Ctrl+C to stop)...");

const changeStream = wardAlerts.watch(pipeline);

try {
  while (changeStream.hasNext()) {
    const event = changeStream.next();
    const alert = event.fullDocument || {};
    print(
      `[CRITICAL WARD ALERT] ward=${alert.ward_name} ` +
      `message=${alert.message || "capacity reached"} at=${event.wallTime}`
    );
  }
} finally {
  changeStream.close();
}

// Day 10 Set 1: MongoDB change stream listener for retail product price changes
// Requires a MongoDB replica set (or mongos). For oldPrice on updates, enable pre-images:
//   db.getSiblingDB("day10_retail_price_audit").runCommand({
//     collMod: "products",
//     changeStreamPreAndPostImages: { enabled: true }
//   });

const targetDb = db.getSiblingDB("day10_retail_price_audit");
const products = targetDb.getCollection("products");

const pipeline = [
  {
    $match: {
      operationType: { $in: ["insert", "update"] },
      $or: [
        { operationType: "insert", "fullDocument.selling_price": { $exists: true } },
        { "updateDescription.updatedFields.selling_price": { $exists: true } }
      ]
    }
  }
];

const options = {
  fullDocument: "updateLookup",
  fullDocumentBeforeChange: "whenAvailable"
};

print("Watching day10_retail_price_audit.products for price changes (Ctrl+C to stop)...");

const changeStream = products.watch(pipeline, options);

try {
  while (changeStream.hasNext()) {
    const event = changeStream.next();
    const doc = event.fullDocument || {};
    const beforeDoc = event.fullDocumentBeforeChange;
    const oldPrice = beforeDoc ? beforeDoc.selling_price : "unavailable (pre-images not enabled)";
    const newPrice =
      event.operationType === "update"
        ? event.updateDescription.updatedFields.selling_price
        : doc.selling_price;

    print(
      `[${event.operationType.toUpperCase()}] sku=${doc.sku || event.documentKey._id} ` +
      `oldPrice=${oldPrice} newPrice=${newPrice} at=${event.wallTime}`
    );
  }
} finally {
  changeStream.close();
}

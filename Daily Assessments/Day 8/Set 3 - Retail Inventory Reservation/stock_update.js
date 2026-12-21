/* ============================================================================
   Day 8 - Set 3: Retail Inventory Reservation (MongoDB 8.0 / mongosh)
   File: stock_update.js
   Demonstrates:
     - Single-document atomic stock decrement using $inc + conditional filter
       { sku, stock_qty: { $gte: qty } } — NO multi-document transaction needed!
   Run with: mongosh --file stock_update.js
   ============================================================================ */

const invDb = db.getSiblingDB("retail_inventory_db");

invDb.products.drop();
invDb.products.insertMany([
  { sku: "SKU-101", product_name: "Laptop Air",       category: "Electronics", stock_qty: 10 },
  { sku: "SKU-102", product_name: "Noise Headphones", category: "Electronics", stock_qty:  4 }
]);

function reserveSingleSkuAtomic(sku, qty) {
  // Single-document operations in MongoDB are ALWAYS atomic at the document level
  // (even on a standalone server, with no replica-set transaction overhead).
  const res = invDb.products.updateOne(
    { sku: sku, stock_qty: { $gte: qty } },
    { $inc: { stock_qty: -qty } }
  );

  if (res.modifiedCount === 1) {
    print(`RESERVED: ${qty} unit(s) of ${sku}.`);
    return true;
  } else {
    print(`REJECTED: Insufficient stock or unknown SKU for ${sku} (requested ${qty}).`);
    return false;
  }
}

// 1. Valid atomic reservation (SKU-101: 10 -> 8)
reserveSingleSkuAtomic("SKU-101", 2);

// 2. Oversell attempt (SKU-102 only has 4, requesting 10) -> atomically rejected!
reserveSingleSkuAtomic("SKU-102", 10);

print("--- Final Product Stock ---");
printjson(invDb.products.find({}, { _id: 0 }).sort({ sku: 1 }).toArray());

/* ----------------------------------------------------------------------------
   CONTRAST WITH MULTI-DOCUMENT TRANSACTIONS:
   When reserving MULTIPLE SKUs (e.g. SKU-101 AND SKU-102) together with inserting
   an `orders` document, a single-document $inc cannot guarantee all-or-nothing
   across collections. In that case, wrap all writes inside:
       const session = db.getMongo().startSession();
       session.startTransaction();
       ... decrement SKU-101, decrement SKU-102, insert order ...
       session.commitTransaction(); // or abortTransaction() if any step fails
   ---------------------------------------------------------------------------- */

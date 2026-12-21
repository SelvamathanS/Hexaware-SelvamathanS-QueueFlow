// Day 5 - Set 1: reviews and search_activity collections

const dbRef = db.getSiblingDB("retail_inventory_db");

dbRef.reviews.drop();
dbRef.search_activity.drop();

dbRef.createCollection("reviews", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["sku", "customer_id", "rating", "review_text", "created_at"],
      additionalProperties: false,
      properties: {
        _id: { bsonType: "objectId" },
        sku: {
          bsonType: "string",
          pattern: "^SKU-[A-Z]+-[0-9]+$",
          description: "Format like SKU-EL-101"
        },
        customer_id: { bsonType: "string" },
        rating: {
          bsonType: "int",
          minimum: 1,
          maximum: 5
        },
        title: { bsonType: "string" },
        review_text: {
          bsonType: "string",
          minLength: 5
        },
        verified_purchase: { bsonType: "bool" },
        helpful_votes: {
          bsonType: "int",
          minimum: 0
        },
        tags: {
          bsonType: "array",
          items: { bsonType: "string" }
        },
        created_at: { bsonType: "date" }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

dbRef.reviews.createIndex({ sku: 1, created_at: -1 });

dbRef.createCollection("search_activity", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["session_id", "query_text", "results_count", "searched_at"],
      properties: {
        session_id: { bsonType: "string" },
        customer_id: { bsonType: ["string", "null"] },
        query_text: { bsonType: "string" },
        filters: { bsonType: "object" },
        results_count: { bsonType: "int", minimum: 0 },
        clicked_skus: { bsonType: "array", items: { bsonType: "string" } },
        searched_at: { bsonType: "date" }
      }
    }
  }
});

dbRef.reviews.insertMany([
  {
    sku: "SKU-EL-101",
    customer_id: "CUST-1001",
    rating: NumberInt(5),
    title: "Superb noise cancellation",
    review_text: "Blocks metro noise effortlessly and battery lasts all week.",
    verified_purchase: true,
    helpful_votes: NumberInt(12),
    tags: ["audio", "battery", "commute"],
    created_at: new Date("2026-10-01T09:15:00Z")
  },
  {
    sku: "SKU-EL-101",
    customer_id: "CUST-1004",
    rating: NumberInt(4),
    title: "Comfortable for long calls",
    review_text: "Soft ear cushions and crisp microphone; carrying pouch could be stiffer.",
    verified_purchase: true,
    helpful_votes: NumberInt(4),
    tags: ["comfort", "work-from-home"],
    created_at: new Date("2026-10-04T14:30:00Z")
  },
  {
    sku: "SKU-EL-102",
    customer_id: "CUST-1002",
    rating: NumberInt(5),
    title: "Charges laptop and phone",
    review_text: "Compact 65W charger replaces two bulky adapters when travelling.",
    verified_purchase: true,
    helpful_votes: NumberInt(9),
    tags: ["travel", "fast-charging"],
    created_at: new Date("2026-10-05T11:00:00Z")
  },
  {
    sku: "SKU-FU-401",
    customer_id: "CUST-1007",
    rating: NumberInt(3),
    title: "Good lumbar support",
    review_text: "Assembly took 45 minutes and armrests wobble slightly.",
    verified_purchase: false,
    helpful_votes: NumberInt(2),
    tags: ["office", "assembly"],
    created_at: new Date("2026-10-08T16:45:00Z")
  },
  {
    sku: "SKU-EL-199",
    customer_id: "CUST-1010",
    rating: NumberInt(2),
    title: "Slow charging speed",
    review_text: "Legacy cable works but does not support modern fast charging.",
    verified_purchase: true,
    helpful_votes: NumberInt(0),
    tags: ["legacy"],
    created_at: new Date("2026-10-09T08:20:00Z")
  }
]);

dbRef.search_activity.insertMany([
  {
    session_id: "SES-9001",
    customer_id: "CUST-1001",
    query_text: "noise cancelling headphones",
    filters: { category: "Electronics", max_price: 6000 },
    results_count: NumberInt(4),
    clicked_skus: ["SKU-EL-101"],
    searched_at: new Date("2026-10-01T08:50:00Z")
  },
  {
    session_id: "SES-9002",
    customer_id: null,
    query_text: "ergonomic chair mesh",
    filters: { in_stock_only: true },
    results_count: NumberInt(2),
    clicked_skus: ["SKU-FU-401"],
    searched_at: new Date("2026-10-08T12:10:00Z")
  }
]);

// Verified reviews for SKU-EL-101, highest rating first
print("\n--- Verified reviews for SKU-EL-101 ---");
dbRef.reviews
  .find(
    { sku: "SKU-EL-101", verified_purchase: true },
    { _id: 0, sku: 1, customer_id: 1, rating: 1, title: 1, helpful_votes: 1 }
  )
  .sort({ rating: -1, created_at: -1 })
  .forEach((doc) => printjson(doc));

const updateResult = dbRef.reviews.updateOne(
  { sku: "SKU-EL-101", customer_id: "CUST-1004" },
  {
    $inc: { helpful_votes: NumberInt(3) },
    $addToSet: { tags: "verified-audio" }
  }
);
print("\n--- updateOne result ---");
printjson(updateResult);

const deleteResult = dbRef.reviews.deleteOne({ sku: "SKU-EL-199", customer_id: "CUST-1010" });
print("\n--- deleteOne result ---");
printjson(deleteResult);

print("\nRemaining reviews count:", dbRef.reviews.countDocuments());

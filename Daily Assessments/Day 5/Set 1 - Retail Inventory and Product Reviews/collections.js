/* ============================================================================
   Day 5 - Set 1: Retail Inventory and Product Reviews
   Target Engine: MongoDB 8.0 (mongosh)
   Script: collections.js
   Purpose: Creates the `reviews` collection with a $jsonSchema validator and
            a `search_activity` collection, then performs insertMany, find,
            updateOne, and deleteOne.
   ============================================================================ */

const dbRef = db.getSiblingDB("retail_inventory_db");

/* Reset collections for idempotent reruns */
dbRef.reviews.drop();
dbRef.search_activity.drop();

/* 1. Create `reviews` collection with strict $jsonSchema validation */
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
          description: "Must match SKU format such as SKU-EL-101"
        },
        customer_id: {
          bsonType: "string",
          description: "Identifier of the reviewing customer"
        },
        rating: {
          bsonType: "int",
          minimum: 1,
          maximum: 5,
          description: "Integer star rating between 1 and 5"
        },
        title: {
          bsonType: "string",
          description: "Optional short headline for the review"
        },
        review_text: {
          bsonType: "string",
          minLength: 5,
          description: "Free-text product review"
        },
        verified_purchase: {
          bsonType: "bool",
          description: "Whether the review came from a verified order"
        },
        helpful_votes: {
          bsonType: "int",
          minimum: 0,
          description: "Count of helpful votes"
        },
        tags: {
          bsonType: "array",
          items: { bsonType: "string" },
          description: "Optional free-form review tags"
        },
        created_at: {
          bsonType: "date",
          description: "Timestamp when review was submitted"
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

/* Useful index for SKU lookups and sorting by newest review */
dbRef.reviews.createIndex({ sku: 1, created_at: -1 });

/* 2. Create `search_activity` collection for high-volume clickstream queries */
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

/* 3. insertMany on `reviews` */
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

/* Sample `search_activity` documents */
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

/* 4. find: retrieve verified reviews for SKU-EL-101 sorted by rating desc */
print("\n--- Verified reviews for SKU-EL-101 ---");
dbRef.reviews
  .find(
    { sku: "SKU-EL-101", verified_purchase: true },
    { _id: 0, sku: 1, customer_id: 1, rating: 1, title: 1, helpful_votes: 1 }
  )
  .sort({ rating: -1, created_at: -1 })
  .forEach((doc) => printjson(doc));

/* 5. updateOne: increment helpful_votes and append a tag */
const updateResult = dbRef.reviews.updateOne(
  { sku: "SKU-EL-101", customer_id: "CUST-1004" },
  {
    $inc: { helpful_votes: NumberInt(3) },
    $addToSet: { tags: "verified-audio" }
  }
);
print("\n--- updateOne result ---");
printjson(updateResult);

/* 6. deleteOne: remove the review for the discontinued SKU-EL-199 */
const deleteResult = dbRef.reviews.deleteOne({ sku: "SKU-EL-199", customer_id: "CUST-1010" });
print("\n--- deleteOne result ---");
printjson(deleteResult);

/* Confirm remaining count */
print("\nRemaining reviews count:", dbRef.reviews.countDocuments());

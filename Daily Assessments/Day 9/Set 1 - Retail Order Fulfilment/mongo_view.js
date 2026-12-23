// Day 9 Set 1: MongoDB order status counts view

const dbRef = db.getSiblingDB("day9_retail_fulfilment");

dbRef.vw_order_status_counts.drop();
dbRef.orders.drop();

dbRef.orders.insertMany([
  { orderId: 101, customer: "Arun Kumar",   status: "Pending",    orderTotal: 4900,  orderDate: new Date("2026-12-13T09:15:00Z") },
  { orderId: 102, customer: "Divya Nair",   status: "Pending",    orderTotal: 4800,  orderDate: new Date("2026-12-16T10:30:00Z") },
  { orderId: 103, customer: "Karthik Rao",  status: "Pending",    orderTotal: 14500, orderDate: new Date("2026-12-18T11:45:00Z") },
  { orderId: 104, customer: "Meera Iyer",   status: "Pending",    orderTotal: 8500,  orderDate: new Date("2026-12-19T14:00:00Z") },
  { orderId: 105, customer: "Vikram Menon", status: "Processing", orderTotal: 850,   orderDate: new Date("2026-12-22T08:20:00Z") },
  { orderId: 106, customer: "Arun Kumar",   status: "Processing", orderTotal: 4200,  orderDate: new Date("2026-12-17T12:10:00Z") },
  { orderId: 107, customer: "Priya Subram", status: "Shipped",    orderTotal: 4900,  orderDate: new Date("2026-12-20T15:40:00Z") },
  { orderId: 108, customer: "Anitha Jose",  status: "Shipped",    orderTotal: 3200,  orderDate: new Date("2026-12-21T09:05:00Z") },
  { orderId: 109, customer: "Deepak Das",   status: "Delivered",  orderTotal: 14500, orderDate: new Date("2026-12-09T16:00:00Z") },
  { orderId: 110, customer: "Suresh Babu",  status: "Delivered",  orderTotal: 3200,  orderDate: new Date("2026-12-05T10:00:00Z") },
  { orderId: 111, customer: "Nisha Verma",  status: "Delivered",  orderTotal: 6100,  orderDate: new Date("2026-12-02T13:25:00Z") },
  { orderId: 112, customer: "Rohan Pillai", status: "Cancelled",  orderTotal: 1200,  orderDate: new Date("2026-12-14T17:10:00Z") },
  { orderId: 113, customer: "Kavya Shetty", status: "Cancelled",  orderTotal: 2400,  orderDate: new Date("2026-12-11T11:30:00Z") },
  { orderId: 114, customer: "Arun Kumar",   status: "Processing", orderTotal: 2550,  orderDate: new Date("2026-12-22T18:00:00Z") }
]);

dbRef.createView("vw_order_status_counts", "orders", [
  {
    $group: {
      _id: "$status",
      orderCount: { $sum: 1 },
      totalValue: { $sum: "$orderTotal" }
    }
  },
  {
    $project: {
      _id: 0,
      status: "$_id",
      orderCount: 1,
      totalValue: 1
    }
  },
  { $sort: { totalValue: -1 } }
]);

print("vw_order_status_counts:");
printjson(dbRef.vw_order_status_counts.find().toArray());

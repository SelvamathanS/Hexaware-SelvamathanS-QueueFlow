# Set 1 – Online Grocery Delivery Application: Product Backlog

## 1. Product Vision Statement

> **For** busy families and working professionals within our supermarket chain's delivery zones **who** want fresh groceries without spending an hour in store queues, **our Online Grocery Delivery App** is a mobile and web ordering platform **that** lets customers browse live store stock, build a cart in minutes, pick a convenient delivery window, and track their order until it reaches their door. **Unlike** generic aggregator apps that charge high markups and show stale stock, **our product** connects directly to local store inventory with honest shelf pricing and predictable local delivery slots.

---

## 2. Scrum Roles and Realistic Anti-Patterns

| Scrum Role | Who Plays It (This Project) | Key Responsibility | One Realistic Anti-Pattern |
|---|---|---|---|
| **Product Owner (PO)** | Retail Digital Manager (from the supermarket chain) | Owns the Product Goal, orders the backlog by business value, clarifies store/pricing rules, and accepts completed work. | **Micromanaging the "how":** Telling developers which database table to use or designing API payloads instead of explaining the customer outcome and letting the team decide the technical solution. |
| **Scrum Master (SM)** | Agile Facilitator supporting the delivery squad | Helps the team follow Scrum habits, facilitates Sprint events, coaches on INVEST/estimation, and removes blockers (like waiting on payment gateway sandbox keys). | **Acting like a status-meeting project manager:** Spending the Daily Scrum asking every developer for a percent-complete report, assigning tickets personally, and logging hours instead of helping the team self-manage. |
| **Developers** | Full-stack engineers, mobile engineer, QA engineer, UI/UX designer | Design, build, test, and integrate working increments each sprint; collaboratively size backlog items and uphold the Definition of Done. | **Skipping testing to "finish" stories faster:** Moving a card to `Done` once the code works on a local laptop—without automated tests, edge-case checks, or code review—pushing bugs into Sprint 2. |

---

## 3. Epics and User Stories (12 Stories)

### Epic E1 – Browse and Search (`GRO-E1`)
- **GRO-01:** As a customer, I want to browse groceries by category such as fruits, dairy, and pantry staples, so that I can quickly find everyday items without scrolling through the entire catalogue.
- **GRO-02:** As a customer, I want to view a product's name, photo, price, pack size, and stock status, so that I know what I am buying before adding it to my cart.
- **GRO-03:** As a customer, I want to search for products by keyword, so that I can locate specific items like "brown bread" or "olive oil" right away.
- **GRO-04:** As a health-conscious shopper, I want to filter products by price range and tags like vegan or gluten-free, so that I only see items that fit my budget and diet.

### Epic E2 – Cart and Checkout (`GRO-E2`)
- **GRO-05:** As a customer, I want to add items to my cart and change their quantities or remove them, so that I can adjust my order before paying.
- **GRO-06:** As a budget-minded customer, I want to enter a valid promo code on the checkout screen, so that I can get eligible discounts on my grocery bill.
- **GRO-07:** As a customer, I want to pick a saved delivery address and an available two-hour delivery slot, so that my groceries arrive when someone is home.
- **GRO-08:** As a customer, I want to pay for my order using UPI or card and receive an order confirmation ID, so that my order is confirmed and sent for packing.

### Epic E3 – Delivery Tracking (`GRO-E3`)
- **GRO-09:** As a customer, I want to see my order move through Placed, Packed, Out for Delivery, and Delivered stages, so that I know what is happening with my order.
- **GRO-10:** As a customer, I want to receive a push or SMS alert when my order is out for delivery and when it arrives, so that I do not miss the delivery person.
- **GRO-11:** As a customer, I want to see the assigned rider's first name, masked phone number, and estimated arrival window, so that I can coordinate gate access if needed.
- **GRO-12:** As a customer, I want to cancel an order before it reaches the Packed stage and see the refund status, so that I am not charged for groceries I no longer need.

---

## 4. INVEST Checklist Review (All 12 Stories)

Key: **I** = Independent · **N** = Negotiable · **V** = Valuable · **E** = Estimable · **S** = Small · **T** = Testable

| ID | I | N | V | E | S | T | Status & Review Note |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---|
| GRO-01 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Standard category tree from existing catalog DB. |
| GRO-02 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Used as the **reference story (2 pts)**. |
| GRO-03 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Simple substring/full-text search over product names. |
| GRO-04 | Pass | Pass | Pass | Pass | **Rewrite** | **Rewrite** | Initial draft was too vague to estimate or test; rewritten below. |
| GRO-05 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Covers add, increment, decrement, and remove in one cart slice. |
| GRO-06 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Discount rules negotiated with PO (percentage or flat cap). |
| GRO-07 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Assumes at least one address exists; slot capacity checked server-side. |
| GRO-08 | **Rewrite** | Pass | Pass | Pass | **Rewrite** | Pass | Initial draft bundled 4 features together; split and rewritten below. |
| GRO-09 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Pulls current order stage from backend status endpoint. |
| GRO-10 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Uses mock/provider gateway for push/SMS; testable via staging hook. |
| GRO-11 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Phone number masking rule confirmed so rider privacy is protected. |
| GRO-12 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Clear business rule: allowed only while status is `Placed`. |

### Stories Rewritten After INVEST Check (Before → After)

#### Rewrite 1 – `GRO-04` (Failed **Small** and **Testable**)
- **Before:** *"As a user, I want smart filters so shopping is better."*
- **Why it failed:** "Smart filters" and "better" mean nothing concrete. Developers cannot estimate it, and QA cannot tell when it passes. Does it mean brand, allergy, discount, sort order, or AI recommendations?
- **After:** *"As a health-conscious shopper, I want to filter products by price range and tags like vegan or gluten-free, so that I only see items that fit my budget and diet."*
- **Result:** Concrete filter inputs (`price min/max`, `dietary tags`), fits comfortably in one sprint (5 pts), and can be tested with clear pass/fail cases.

#### Rewrite 2 – `GRO-08` (Failed **Independent** and **Small**)
- **Before:** *"As a customer, I want to add items, choose a delivery slot, apply coupons, pay with any payment gateway, and download a PDF receipt."*
- **Why it failed:** This was basically the entire checkout epic squeezed into one story. It was way too big for a single sprint and tangled together cart logic, coupons, slot locking, and payment integration.
- **After:** *"As a customer, I want to pay for my order using UPI or card and receive an order confirmation ID, so that my order is confirmed and sent for packing."*
- **Result:** Separated cart edits (`GRO-05`), promo codes (`GRO-06`), and slot selection (`GRO-07`) into their own stories. Limiting payment methods in v1 to UPI/card kept `GRO-08` at 8 points instead of an unshippable blob.

---

## 5. Acceptance Criteria (Given / When / Then – 5 Stories)

### GRO-02 – View Product Details
- **Scenario 1 (In-stock item):**
  - **Given** a product "Whole Wheat Bread (400g)" is marked `In Stock` with price ₹55,
  - **When** the customer taps the product card,
  - **Then** the detail page displays the photo, full name, pack size (`400g`), price (`₹55`), stock badge (`In Stock`), and an enabled `Add to Cart` button.
- **Scenario 2 (Out-of-stock item – Negative):**
  - **Given** a product "Organic Honey (500g)" has stock quantity `0`,
  - **When** the customer opens its detail page,
  - **Then** the page displays `Out of Stock` and disables the `Add to Cart` button.

### GRO-03 – Search Products by Keyword
- **Scenario 1 (Matching products found):**
  - **Given** the store catalogue contains "Olive Oil 500ml" and "Extra Virgin Olive Oil 1L",
  - **When** the customer enters `"olive oil"` and submits the search,
  - **Then** both products are returned with their image, price, and pack size within 2 seconds.
- **Scenario 2 (No matches – Negative):**
  - **Given** no product in the catalogue matches `"dragonfruit jam"`,
  - **When** the customer searches for `"dragonfruit jam"`,
  - **Then** the app shows `"No products found for 'dragonfruit jam'"` and offers a button to clear the search.

### GRO-05 – Add and Update Item Quantities in Cart
- **Scenario 1 (Quantity update):**
  - **Given** the customer has `1` packet of milk (₹30) in the cart,
  - **When** they tap `+` to increase the quantity to `3`,
  - **Then** the cart updates the quantity to `3`, recalculates the line total to `₹90`, and updates the cart badge count.
- **Scenario 2 (Removing last unit):**
  - **Given** the customer has `1` loaf of bread in the cart,
  - **When** they tap `-` to drop quantity to `0`,
  - **Then** the item is removed from the cart and the subtotal recalculates immediately.

### GRO-06 – Apply a Promo Code at Checkout *(Negative Scenario Included)*
- **Scenario 1 (Valid promo code):**
  - **Given** the cart subtotal is ₹800 and promo code `FRESH10` gives 10% off on orders above ₹500,
  - **When** the customer enters `FRESH10` and taps `Apply`,
  - **Then** a discount of ₹80 is shown and the payable total updates to ₹720 (excluding delivery fee).
- **Scenario 2 (Expired or invalid promo code – Negative):**
  - **Given** promo code `WINTER20` expired yesterday (or does not exist),
  - **When** the customer enters `WINTER20` and taps `Apply`,
  - **Then** the app rejects the code with `"This promo code is invalid or has expired"` and leaves the cart total unchanged.

### GRO-08 – Place Order with Online Payment *(Negative Scenario Included)*
- **Scenario 1 (Successful payment):**
  - **Given** the customer has a valid cart, a saved delivery address, and a selected delivery slot,
  - **When** the payment gateway confirms a successful UPI or card payment,
  - **Then** the order is saved with status `Placed`, the customer receives a unique order confirmation ID, and the cart is cleared.
- **Scenario 2 (Payment declined – Negative):**
  - **Given** the customer initiates card payment at checkout,
  - **When** the payment gateway returns a `DECLINED` or timeout response,
  - **Then** no confirmed order is created, an error message explains `"Payment failed — please retry or choose another method"`, and the cart items remain intact.

---

## 6. MoSCoW Prioritisation and Planning Poker Estimation

### Reference Story Justification
We chose **`GRO-02` (View product details)** as our **2-point reference story**.
- It is small, well understood, and touches all normal layers (simple API call, DB read, mobile/web UI rendering, unit tests, and an out-of-stock state) without external third-party dependencies.
- Using a 2-point story (instead of a tiny 1-point text change) gives the team a comfortable middle-low benchmark: things about 1.5x–2x bigger become `3` or `5`, while risky payment gateway integration lands at `8`.

### Prioritised & Estimated Backlog Table

| ID | Epic | User Story Summary | MoSCoW | Points | Status | Planned Sprint |
|---|---|---|---|---:|---|---|
| GRO-01 | E1 – Browse & Search | Browse groceries by category | Must Have | 3 | Done | Sprint 1 |
| GRO-02 | E1 – Browse & Search | View product details *(Ref Story)* | Must Have | 2 | Done | Sprint 1 |
| GRO-03 | E1 – Browse & Search | Search products by keyword | Must Have | 3 | In Review | Sprint 1 |
| GRO-04 | E1 – Browse & Search | Filter results by price and dietary tags | Could Have | 5 | To Do | Sprint 3 |
| GRO-05 | E2 – Cart & Checkout | Add, update, and remove cart items | Must Have | 3 | Done | Sprint 1 |
| GRO-06 | E2 – Cart & Checkout | Apply a promo code at checkout | Could Have | 3 | To Do | Sprint 3 |
| GRO-07 | E2 – Cart & Checkout | Choose delivery address and time slot | Must Have | 5 | In Progress | Sprint 2 |
| GRO-08 | E2 – Cart & Checkout | Place order with UPI/card payment | Must Have | 8 | To Do | Sprint 2 |
| GRO-09 | E3 – Delivery Tracking | View live order status stages | Must Have | 5 | In Progress | Sprint 2 |
| GRO-10 | E3 – Delivery Tracking | Receive dispatch and delivery alerts | Should Have | 3 | To Do | Sprint 3 |
| GRO-11 | E3 – Delivery Tracking | View rider contact (masked) and ETA | Should Have | 5 | To Do | Sprint 3 |
| GRO-12 | E3 – Delivery Tracking | Cancel order before packing starts | Should Have | 3 | To Do | Sprint 3 |
| **Total** | | **12 Stories** | | **48** | | |

### Summary Totals
- **By Epic:**
  - E1 – Browse and Search: `3 + 2 + 3 + 5` = **13 pts** (4 stories)
  - E2 – Cart and Checkout: `3 + 3 + 5 + 8` = **19 pts** (4 stories)
  - E3 – Delivery Tracking: `5 + 3 + 5 + 3` = **16 pts** (4 stories)
  - **Grand Total:** `13 + 19 + 16` = **48 pts**
- **By MoSCoW Priority:**
  - **Must Have:** 7 stories = **29 pts** (`GRO-01, 02, 03, 05, 07, 08, 09`)
  - **Should Have:** 3 stories = **11 pts** (`GRO-10, 11, 12`)
  - **Could Have:** 2 stories = **8 pts** (`GRO-04, 06`)
  - **Won't Have (this release):** Weekly auto-repeat subscriptions, recipe-to-cart suggestions, loyalty coin redemption.
  - Check: `29 + 11 + 8 = 48 pts`.

### Current JIRA Board Snapshot (`jira_board.csv`)
- **Done:** 3 stories (8 pts) — `GRO-01`, `GRO-02`, `GRO-05`
- **In Review:** 1 story (3 pts) — `GRO-03`
- **In Progress:** 2 stories (10 pts) — `GRO-07`, `GRO-09`
- **To Do:** 6 stories (27 pts) — `GRO-04`, `GRO-06`, `GRO-08`, `GRO-10`, `GRO-11`, `GRO-12`
- Check: `8 + 3 + 10 + 27 = 48 pts` across `12` stories.

See [dor_dod.md](dor_dod.md) for the team's Definition of Ready and Definition of Done, and [jira_board.csv](jira_board.csv) for the JIRA-importable board export.

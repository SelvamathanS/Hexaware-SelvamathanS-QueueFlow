# Set 2 - Airline Web Check-in - Blocked Dependency (Sprint Plan & Refinement)

**Team:** 6 members (3 backend/API, 2 frontend, 1 QA/automation)  
**Working Days in Delivery Window:** 8 working days  
**Focus Factor:** 70% (`0.70`) — accounts for ceremonies, code reviews, support, and context switching  

---

## 1. Team Capacity Calculation & Story Point Commitment

$$\text{Effective Capacity} = 6 \text{ members} \times 8 \text{ working days} \times 0.70 = 48 \times 0.70 = \mathbf{33.6 \text{ effective person-days}}$$

### Converting Person-Days to Story Points

Person-days measure available time, while story points measure relative complexity. Using the team's historical baseline from the previous three sprints *(sample assumption labeled clearly for this simulation)*:

- **Historical ratio:** `0.80` story points per effective person-day (roughly `1.25` effective person-days per story point).
- **Calculated capacity in points:** `33.6 × 0.80 = 26.88 story points`.
- **Committed points:** **26 story points** (rounded down conservatively so the team retains a `0.88`-pt buffer for minor defects and integration surprises).

---

## 2. Sprint Goal & Selected Stories

### Sprint Goal

> Passengers on single-leg domestic bookings can look up their PNR, confirm passenger details, select a standard seat (or attempt a paid seat upgrade), view baggage allowance, and generate a scannable QR boarding pass in staging with all automated acceptance tests passing.

**Measurability:** All core check-in steps (`CHK-201` to `CHK-203`, `CHK-205`, `CHK-206`) work end-to-end on staging without manual DB edits, and `CHK-204` completes sandbox payment verification once the gateway is back online.

### Selected Stories (Total = 26 Points)

| ID | User Story | Priority | Points |
| --- | --- | --- | :---: |
| CHK-201 | PNR & last-name booking lookup | High | 3 |
| CHK-202 | Passenger details & passport/ID validation | High | 5 |
| CHK-203 | Standard seat map & free seat selection | High | 5 |
| CHK-204 | Paid seat-upgrade selection & payment checkout *(blocked mid-sprint)* | High | 5 |
| CHK-205 | Baggage allowance display & add extra bag selector | Medium | 3 |
| CHK-206 | Mobile boarding pass PDF & QR code generation | High | 5 |

**Total check:** `3 + 5 + 5 + 5 + 3 + 5 = 26 points`

---

## 3. Definition of Ready (DoR) Check for Each Selected Story

Checklist applied during Sprint Planning:
1. Clear user story & business value
2. Testable acceptance criteria (AC)
3. Estimated by the full team
4. Dependencies identified
5. UI mockups / API specs available
6. Fits inside one sprint

| Story | Clear Value | Testable AC | Estimated | Dependencies Identified | Specs / Access Ready | Fits in Sprint | DoR Result & Notes |
| --- | :---: | :---: | :---: | :---: | :---: | :---: | --- |
| **CHK-201** (3 pts) | Pass | Pass | Pass | Pass | Pass (Reservation API v2) | Pass | **Ready** — sample PNR test records available in staging. |
| **CHK-202** (5 pts) | Pass | Pass | Pass | Pass | Pass (ID regex rules signed off) | Pass | **Ready** — validation rules confirmed with Ops. |
| **CHK-203** (5 pts) | Pass | Pass | Pass | Pass | Pass (Figma + Seat Inventory API) | Pass | **Ready** — seat-lock timeout agreed at 10 minutes. |
| **CHK-204** (5 pts) | Pass | Pass | Pass | Pass | Conditional *(external vendor)* | Pass | **Ready at Sprint Planning** — sandbox credentials worked on Day 1, noted as external vendor dependency; vendor outage began mid-sprint on Day 4 (`IMP-201`). |
| **CHK-205** (3 pts) | Pass | Pass | Pass | Pass | Pass (Fare-class rules table) | Pass | **Ready** — read-only fare rules endpoint verified. |
| **CHK-206** (5 pts) | Pass | Pass | Pass | Pass | Pass (IATA BCBP QR format doc) | Pass | **Ready** — QR scanner test app ready for QA. |

*Lesson noted:* Even when a dependency passes DoR on Day 1, external sandboxes can still fail mid-sprint—so noting external risk early helped the team build a fallback stub quickly.

---

## 4. Backlog Refinement Session (Next Sprint's Top 5 Stories)

**Goal:** Refine the top 5 candidate stories for the next sprint so they meet DoR before Sprint Planning.

### Top 5 Stories Entering Refinement

| ID | Story Summary | Initial Estimate | Action Needed |
| --- | --- | :---: | --- |
| CHK-301 | Multi-passenger international check-in with visa verification, lounge pass, and payment | **13 pts** | **Oversized — split vertically** |
| CHK-302 | Flight status & gate-change SMS notification opt-in | 5 pts | Ready after SMS template sign-off |
| CHK-303 | Special assistance request (wheelchair / meal preference) | 3 pts | Ready |
| CHK-304 | Remember frequent-flyer number during check-in | 2 pts | Ready |
| CHK-305 | Self-service check-in cancellation / seat release | 5 pts | Ready after cut-off rule check (60 min pre-departure) |

### Vertical Split of Oversized Story (`CHK-301` — 13 pts)

Instead of splitting horizontally into "DB / Backend / Frontend" (which delivers zero usable value until everything is done), the team sliced `CHK-301` **vertically** into thin end-to-end features that each include UI, API, and tests:

| New ID | Vertical Slice | New Estimate | Notes |
| --- | --- | :---: | --- |
| CHK-301A | Multi-passenger booking retrieval & individual check-in toggle | **3 pts** | Lets families check in selected passengers on one PNR |
| CHK-301B | International passport number & 6-month expiry validation | **3 pts** | Pure validation rule + clear error messages |
| CHK-301C | Visa / transit document upload & agent manual-review flag | **5 pts** | File upload, S3 storage, and flag visible to airport desk |
| CHK-301D | Lounge pass add-on selection (free voucher / loyalty redemption only) | **2 pts** | Avoids payment gateway dependency |
| *CHK-301E (deferred)* | *Paid lounge pass checkout via payment gateway* | *(3 pts — later)* | *Held back until gateway sandbox stability is proven (`IMP-201`)* |

**Re-estimation check:**
- Core split slices (`CHK-301A` to `CHK-301D`): `3 + 3 + 5 + 2 = 13 points`.
- Splitting surfaced `CHK-301E` (`3` pts) as a separate paid flow, preventing hidden payment risk from blocking basic international check-in next sprint.
- All 4 new slices are ≤ 5 points and ready for the next Sprint Planning session.

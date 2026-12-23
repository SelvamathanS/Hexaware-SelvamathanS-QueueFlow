# Set 1 - Digital Wallet Application - Mid-Sprint Change

**Team:** 5 developers (3 backend/full-stack, 1 frontend, 1 QA/automation)  
**Sprint:** Sprint 4 (10 working days)  
**Previous velocities:** 21, 24, and 23 story points  

*(Note: The assignment refers to a supplied backlog and completed-points table. Realistic fintech wallet sample tables are included below so all math and decisions are fully traceable.)*

---

## 1. Velocity Calculation, Sprint Backlog & Sprint Goal

### Average Velocity

$$\text{Average Velocity} = \frac{21 + 24 + 23}{3} = \frac{68}{3} = 22.67 \text{ story points}$$

**Commitment decision: 22 story points**

Rounding down to **22 points** is slightly safer than committing 23 because it leaves a small buffer (`0.67` pts) for unexpected bug fixes, code reviews, or integration issues. Committing 23 would also be defensible since `22.67` is closer to `23`, especially if the team had zero carryover in the previous sprint. We picked 22 here to stay realistic for a fintech flow involving money movement.

### Supplied Product Backlog & Initial Selection

| ID | User Story | Priority | Points | Selected? | Reason |
| --- | --- | --- | :---: | :---: | --- |
| WAL-101 | Add money to wallet via UPI | High | 5 | Yes | Core funding flow |
| WAL-102 | Peer-to-peer wallet transfer with PIN check | High | 5 | Yes | Core transfer flow |
| WAL-103 | Transaction history with date filter | High | 3 | Yes | Needed to verify wallet activity |
| WAL-104 | Real-time balance & low-balance push alert | High | 3 | Yes | Helps users track funds accurately |
| WAL-105 | Monthly wallet statement PDF export | Medium | 3 | Yes | Useful reporting feature |
| WAL-106 | Wallet nickname & saved beneficiary labels | Medium | 2 | Yes | Small UX improvement |
| WAL-107 | Copy-to-clipboard receipt share button | Low | 1 | Yes | Small filler item to hit 22 pts |
| WAL-108 | QR code merchant payment scan | Medium | 8 | No | Too big; planned for Sprint 5 |
| WAL-109 | Referral cashback promo banner | Low | 2 | No | Lower business priority |
| WAL-110 | Multi-currency read-only conversion preview | Low | 5 | No | Not needed for MVP release |

**Total selected for Sprint 4:** `5 + 5 + 3 + 3 + 3 + 2 + 1 = 22 points`

### Sprint Goal

> By the end of Sprint 4, wallet users can add money via UPI, send peer-to-peer transfers secured with a PIN check, view updated balances and filtered transaction history, and see automated integration tests passing in staging with zero critical defects.

**How we measure it:** All four core stories (`WAL-101` to `WAL-104`) reach **Done** in staging, UPI top-up and P2P transfer succeed end-to-end with ledger balance matching the transaction log, and zero Sev-1/Sev-2 bugs remain open at Sprint Review.

---

## 2. Task Breakdown & Sprint Board (Snapshot: End of Day 3)

Three selected stories broken down into dev and test tasks with hour estimates:

### WAL-101: Add money to wallet via UPI (5 pts — 28 h total)

| Task ID | Task | Type | Estimate (h) | Owner | Status (Day 3) |
| --- | --- | --- | :---: | --- | --- |
| T-101A | Design UPI callback payload & DB schema | Dev | 4 | Ananya | Done |
| T-101B | Build `/wallet/topup` API with idempotency key | Dev | 8 | Ananya | In Progress |
| T-101C | Build add-money UI form & input validation | Dev | 6 | Karthik | In Progress |
| T-101D | Unit & integration tests (mock UPI gateway) | Test | 6 | Meera | To Do |
| T-101E | QA edge cases (pending/failed callbacks) | Test | 4 | Meera | To Do |

### WAL-102: P2P wallet transfer with PIN check (5 pts — 30 h total)

| Task ID | Task | Type | Estimate (h) | Owner | Status (Day 3) |
| --- | --- | --- | :---: | --- | --- |
| T-102A | Confirm PIN hashing & lockout rule | Dev | 3 | Vikram | Done |
| T-102B | Implement atomic debit/credit ledger transaction | Dev | 10 | Vikram | In Progress |
| T-102C | Build recipient picker & PIN entry modal | Dev | 6 | Priya | To Do |
| T-102D | Concurrency & double-spend automated tests | Test | 7 | Meera | To Do |
| T-102E | QA end-to-end P2P transfer checks | Test | 4 | Meera | To Do |

### WAL-103: Transaction history with date filter (3 pts — 16 h total)

| Task ID | Task | Type | Estimate (h) | Owner | Status (Day 3) |
| --- | --- | --- | :---: | --- | --- |
| T-103A | Create paginated `/wallet/transactions` query & index | Dev | 5 | Vikram | Done |
| T-103B | Build history list screen with date-range picker | Dev | 5 | Karthik | Done |
| T-103C | Automated API + UI filter tests | Test | 4 | Meera | Done |
| T-103D | QA sign-off & empty-state check | Test | 2 | Meera | Done |

**Total estimated effort for these 3 stories:** `28 + 30 + 16 = 74 hours`

### Sprint Board Summary (End of Day 3)

| To Do | In Progress | Done |
| --- | --- | --- |
| **T-101D** Mock UPI integration tests (6 h) | **T-101B** `/wallet/topup` API (8 h) | **T-101A** UPI callback schema (4 h) |
| **T-101E** QA callback edge cases (4 h) | **T-101C** Add-money UI form (6 h) | **T-102A** PIN hashing/lockout rule (3 h) |
| **T-102C** Recipient picker & PIN modal (6 h) | **T-102B** Atomic debit/credit ledger (10 h) | **T-103A** Paginated transactions query (5 h) |
| **T-102D** Double-spend concurrency tests (7 h) | | **T-103B** History list & date picker (5 h) |
| **T-102E** QA end-to-end P2P checks (4 h) | | **T-103C** Automated filter tests (4 h) |
| | | **T-103D** QA sign-off on WAL-103 (2 h) |
| | | *WAL-106 (2 pts) — completed Day 2* |

---

## 3. Daily Stand-Up (Day 3)

**Ananya (Backend Developer):**
- **Yesterday:** Finished `T-101A` (UPI callback payload schema) and started `T-101B` (`/wallet/topup` endpoint with idempotency key support).
- **Today:** Complete the happy-path top-up logic and add failure-state handling so Meera can test tomorrow.
- **Impediment:** The mock UPI sandbox occasionally times out after 5 seconds (`IMP-102`). I can work around it locally with a stub response, so I am not fully blocked yet.

**Karthik (Frontend Developer):**
- **Yesterday:** Closed out `T-103B` (transaction history screen with date filter) and fixed a small CSS alignment issue on mobile view.
- **Today:** Pair briefly with Ananya on the top-up error response format, then finish the validation rules on `T-101C` (add-money UI).
- **Impediment:** None right now.

**Meera (QA / Test Automation):**
- **Yesterday:** Finished `T-103C` and `T-103D`, verified `WAL-103` in staging, and moved it to Done.
- **Today:** Write test cases for `WAL-101` callback failures (`T-101D`) and start drafting concurrency test data for `WAL-102`.
- **Impediment:** Need confirmation on the exact PIN lockout retry count (3 vs 5 attempts) before finalizing negative test cases for `WAL-102` (`IMP-103`).

---

## 4. Mid-Sprint Change Handling (Day 4: Refund-to-Wallet Request)

On Day 4 morning, the business requested an urgent **refund-to-wallet** feature (`WAL-111`) so failed/cancelled orders can credit money back to the customer's wallet instead of taking 5–7 bank days.

### Re-Prioritized Sprint Backlog Decision

| Action | Story | Points | Reason |
| --- | --- | :---: | --- |
| **Added (MVP slice)** | `WAL-111` — Instant refund-to-wallet credit API + ledger entry + basic UI status | **+5** | Urgent business need for failed-order customer support |
| **Deferred to Sprint 5** | `WAL-105` — Monthly wallet statement PDF export | **-3** | Not started yet; does not block the core wallet Sprint Goal |
| **Split to Sprint 5** | `WAL-112` — Refund reconciliation report & email receipt | *(3 pts, backlog)* | Nice-to-have follow-up; kept out of Sprint 4 to limit disruption |
| **Kept as planned** | `WAL-101`, `WAL-102`, `WAL-103`, `WAL-104`, `WAL-106`, `WAL-107` | **19** | `WAL-103` & `WAL-106` are already Done; `WAL-101`, `WAL-102`, `WAL-104` protect the Sprint Goal |

**Net scope change:** `22 - 3 + 5 = 24 story points` (**+2 pts** net scope bump).  
Because the team's previous maximum velocity was **24 points** (avg `22.67`), taking +2 net points is tight but achievable **only** because `WAL-111` was trimmed to an MVP slice and no further changes are accepted in Sprint 4.

### Who Decides?

- **Product Owner (PO):** Decides *what* is added, *what* gets deferred, and approves the trade-off based on business priority.
- **Developers:** Size `WAL-111` (5 pts), flag the refund API spec dependency (`IMP-101`), and tell the PO honestly what fits without cutting quality or skipping tests.
- **Scrum Master (SM):** Facilitates the Day 4 reprioritization meeting, reminds everyone of the Sprint Goal, logs `IMP-101`, and ensures no extra unestimated requests sneak in during the remaining days.

---

## 5. 10-Day Sprint Burndown Table & Trend

Initial Sprint 4 scope = **22 points**, so **Ideal Remaining** drops by `2.2` points per day (`22 ÷ 10`). On Day 4, adding `WAL-111` (+5 pts) and deferring `WAL-105` (-3 pts) causes a **+2 pt net scope bump** in Actual Remaining (`17 → 19`).

| Day | Ideal Remaining | Actual Remaining | Completed Today | Key Event / Story Closed |
| :---: | :---: | :---: | :---: | --- |
| 0 | 22.0 | 22 | 0 | Sprint 4 starts (22 pts committed) |
| 1 | 19.8 | 22 | 0 | Kickoff, schema & UI setup in progress |
| 2 | 17.6 | 20 | 2 | `WAL-106` (2 pts) Done |
| 3 | 15.4 | 17 | 3 | `WAL-103` (3 pts) Done |
| 4 | 13.2 | 19 | 0 | Mid-sprint change: +5 `WAL-111`, -3 `WAL-105` deferred (**+2 net**) |
| 5 | 11.0 | 19 | 0 | Plateau: refining `WAL-111` spec & waiting on refund API contract |
| 6 | 8.8 | 14 | 5 | `WAL-101` (5 pts) Done — UPI top-up merged |
| 7 | 6.6 | 11 | 3 | `WAL-104` (3 pts) Done — balance & alert merged |
| 8 | 4.4 | 6 | 5 | `WAL-102` (5 pts) Done — P2P transfer merged |
| 9 | 2.2 | 1 | 5 | `WAL-111` (5 pts) Done — refund-to-wallet MVP merged |
| 10 | 0.0 | 0 | 1 | `WAL-107` (1 pt) Done — receipt share button merged |

**Arithmetic check:**
- Completed points sum: `0 + 0 + 2 + 3 + 0 + 0 + 5 + 3 + 5 + 5 + 1 = 24 points`.
- Done stories: `WAL-106 (2) + WAL-103 (3) + WAL-101 (5) + WAL-104 (3) + WAL-102 (5) + WAL-111 (5) + WAL-107 (1) = 24 points`.
- Matches the CSV data in [burndown.csv](burndown.csv) exactly.

### Trend Interpretation

1. **Healthy start (Days 0–3):** The team stayed slightly above the ideal line (`20` vs `17.6` on Day 2, `17` vs `15.4` on Day 3), which is normal while larger 5-point stories (`WAL-101`, `WAL-102`) are still in progress.
2. **Day 4 scope bump & Day 5 plateau:** On Day 4, Actual Remaining jumped **up from 17 to 19** because `WAL-111` (+5) outweighed deferring `WAL-105` (-3). Day 5 stayed flat at **19** while developers paused to lock down the refund API payload and finish in-flight code.
3. **Strong recovery (Days 6–10):** Once the refund spec was clarified and `WAL-101` cleared code review, stories closed steadily (`5, 3, 5, 5, 1` pts across Days 6–10). No extra scope was allowed after Day 4, so the team caught up to the ideal line by Day 9 (`1` vs `2.2`) and finished at `0` remaining on Day 10.

---

## 6. Sprint Retrospective

### What Went Well
- Team handled the Day 4 `refund-to-wallet` request calmly by trimming it to an MVP slice instead of accepting the full reporting scope.
- `WAL-103` and `WAL-106` finished early, giving the team breathing room when the change hit.
- Automated idempotency and concurrency tests caught a duplicate-credit edge case in `WAL-111` before merge.

### What to Improve
- External API contracts (especially the refund webhook payload) were not ready when urgent work was brought in, causing a 1-day plateau on Day 5.
- Test environment flakiness (`IMP-102`) slowed down `WAL-101` verification and forced manual re-runs.

### Action Items

| # | Action Item | Owner | Due Date |
| --- | --- | --- | --- |
| 1 | Add a one-page API contract checklist to the mid-sprint change intake rule so no urgent story enters a sprint without sample request/response payloads. | Scrum Master + Ananya | Start of Sprint 5 (Day 1) |
| 2 | Containerize a deterministic WireMock stub for the UPI sandbox inside the CI pipeline so developers and QA do not rely on the flaky shared sandbox. | Meera (QA) | End of Sprint 5 Week 1 (Day 5) |

---

## 7. Definition of Done Mapped to the CI/CD Build Pipeline

To make sure **"Done"** is objective and not just a verbal promise during stand-up, each check in the team's Definition of Done (DoD) is tied directly to a stage in the CI/CD pipeline (`Build → Test → Review → Merge`). A pull request cannot move forward if any required gate fails.

| Pipeline Stage | Automated / Manual Checks | Definition of Done Criterion Satisfied | Failure Action |
| --- | --- | --- | --- |
| **1. Build** | Checkout branch, install pinned dependencies, run formatter/linter (`ruff` / `eslint`), static type check, build app image / compile bundle, secret scan. | Code follows team style rules, compiles cleanly with zero syntax/lint errors, no hard-coded secrets or API keys committed. | Pipeline fails fast in < 2 min; dev fixes locally and pushes again. |
| **2. Test** | Run unit tests (minimum 80% coverage on wallet ledger/service logic), API integration tests against WireMock UPI & refund stubs, basic contract tests, DB migration dry-run. | All acceptance logic and money-safety edge cases (idempotency, double-spend, rollback) pass automatically; no regressions introduced. | Build stays red; PR cannot be merged until failing test is fixed (no skipping tests). |
| **3. Review** | At least 1 peer code review approval (2 reviewers for ledger/money-movement files), verify PR description links to Jira story ID, verify acceptance criteria checklist & manual QA note on staging preview. | Code is readable, maintainable, peer-reviewed for security/edge cases, and matches every acceptance criterion of the story. | Reviewer leaves inline comments or marks *Request changes* until addressed. |
| **4. Merge** | Branch protection enforces green Build + Test + approved Review; squash-merge into `main`; auto-tag commit; auto-deploy to staging; run smoke test; update docs/OpenAPI spec. | Feature is integrated cleanly on `main`, deployed and smoke-tested on staging, API docs updated, and ready for Sprint Review demo. | Smoke test failure triggers automatic rollback and opens a P1 Slack alert. |

**Why this helps the team:** Instead of rushing QA on Day 10, quality checks run on every pull request throughout the sprint. When `WAL-111` came in on Day 4, the exact same gates protected the wallet ledger—nothing went straight to staging without passing tests and peer review.

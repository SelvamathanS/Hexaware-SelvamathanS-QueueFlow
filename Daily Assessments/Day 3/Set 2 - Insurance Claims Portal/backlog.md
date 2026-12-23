# Set 2 – Insurance Claims Portal: Product Backlog

## 1. Product Vision Statement

> **For** policyholders **who** need to lodge a claim after an accident, hospital visit, or property loss without calling a branch or emailing scattered attachments, **our Insurance Claims Portal** is a self-service web portal **that** guides customers through registering a claim, uploading supporting documents, tracking adjuster status, and receiving settlement updates in one place. **Unlike** phone-and-email claims processing that leaves customers guessing for weeks, **our portal** gives clear real-time status tracking, faster document collection, and transparent payout breakdowns.

---

## 2. Waterfall vs Agile (Why Agile Fits This Portal)

| Area | Waterfall | Agile (Scrum) |
|---|---|---|
| **Requirements** | Locked up front in a large spec before coding starts. | Refined as we go through backlog refinement and Sprint Reviews. |
| **Delivery** | One big release at the end (claims, uploads, tracking, and payouts all together). | Working slices every 2-week sprint (e.g., claim registration live in staging first). |
| **Feedback** | Real policyholders and adjusters only see the portal near launch. | Adjusters and pilot users test early flows after every sprint and catch form gaps early. |
| **Risk & Change** | Regulatory or document-rule changes require expensive rework. | New compliance checks or file rules can be re-prioritised right into the next sprint. |

**Why Agile suits this portal:** Insurance rules, required claim documents, and integration details with legacy policy/payout systems rarely stay frozen for six months. If we used Waterfall, we might build an entire portal before discovering that adjusters need a different incident form or that payout verification takes extra fields. Using Scrum lets us deliver thin vertical slices—first proving active-policy lookup and claim registration, then document uploads, then tracking and settlement notifications—getting feedback from real claims staff every two weeks while keeping high-risk integrations visible early.

---

## 3. Epics and User Stories (13 Stories)

### Epic E1 – Claim Registration (`INS-E1`)
- **INS-01:** As a policyholder, I want to enter my policy number and date of birth to confirm my policy is active, so that I only file a claim under valid coverage.
- **INS-02:** As a policyholder, I want to submit the incident date, claim type, estimated loss amount, and short description, so that my claim is formally registered with a reference number.
- **INS-03:** As a policyholder, I want to save an incomplete claim as a draft and resume it later, so that I do not lose what I typed while looking up incident details.
- **INS-04:** As a policyholder, I want to view an acknowledgement summary showing my reference number, submitted details, and next steps, so that I have proof that my claim was logged.

### Epic E2 – Document Upload (`INS-E2`)
- **INS-05:** As a policyholder, I want to upload supporting documents (PDF, JPG, or PNG up to 10 MB each), so that the claims adjuster has evidence to review my claim.
- **INS-06:** As a policyholder, I want to preview attached files and delete any wrong file before adjuster review starts, so that I avoid delaying my claim with incorrect paperwork.
- **INS-07:** As a policyholder, I want to upload additional requested documents directly onto my existing claim after review begins, so that I do not have to send files over email.

### Epic E3 – Claim Tracking (`INS-E3`)
- **INS-08:** As a policyholder, I want to view a list of my submitted claims with reference ID, filing date, claim type, and current status, so that I can quickly find the claim I want to check.
- **INS-09:** As a policyholder, I want to see a step-by-step claim status timeline (Submitted, Under Review, Info Needed, Approved/Rejected, Settled) with timestamps, so that I know where my claim stands.
- **INS-10:** As a policyholder, I want to read adjuster remarks on my claim page when extra info is needed or a claim is declined, so that I understand what to do next.

### Epic E4 – Settlement Notifications (`INS-E4`)
- **INS-11:** As a policyholder, I want to receive an email notification whenever my claim status changes, so that I do not have to log in every day to check.
- **INS-12:** As a policyholder, I want to receive an SMS alert when my claim is approved, rejected, or settled, so that I know the final decision right away.
- **INS-13:** As a policyholder, I want to view the payout breakdown (approved amount, deductible applied, masked bank account, and payment date) on the settlement screen, so that I can verify the transfer.

---

## 4. INVEST Review & Vertical Splitting

Instead of splitting big stories by **technical layer** (e.g., *"Story A: build DB tables"*, *"Story B: build REST API"*, *"Story C: build React UI"* — none of which gives the policyholder anything usable on its own), we spotted oversized stories during refinement and split them **vertically** so every story goes end-to-end (UI + API + DB + validation) and delivers visible user value.

### Oversized Story Found #1 — Full Claim Filing Flow
- **Original Draft (Failed S – Small, I – Independent):** *"As a policyholder, I want to verify my policy, fill in claim details, save drafts, upload all evidence, and get a receipt."* (~21+ points — far too big for one sprint.)
- **Bad Horizontal Split (Avoided):**
  - *Build claim registration React form* (no backend saving)
  - *Build claim registration API & SQL tables* (nothing user can see)
  - *Add file storage integration* (isolated plumbing)
- **Vertical Split Used (Deliverable End-to-End Slices):**
  1. **`INS-01` (3 pts):** Verify active policy end-to-end.
  2. **`INS-02` (5 pts):** Submit incident details & generate reference number end-to-end.
  3. **`INS-03` (3 pts):** Save and resume draft claim end-to-end.
  4. **`INS-04` (2 pts):** Acknowledgement summary screen end-to-end.
  5. **`INS-05` (5 pts):** Upload supporting PDF/JPG/PNG files end-to-end.

### Oversized Story Found #2 — Claim Tracking & Settlement Updates
- **Original Draft (Failed S – Small, T – Testable):** *"As a policyholder, I want full claim tracking, adjuster messaging, email/SMS alerts, and payout details."* (Too broad to finish or test reliably in one sprint.)
- **Vertical Split Used:**
  1. **`INS-08` (3 pts):** List of my submitted claims.
  2. **`INS-09` (5 pts):** Step-by-step status timeline with timestamps.
  3. **`INS-10` (3 pts):** Adjuster remarks display for `Info Needed` / `Rejected`.
  4. **`INS-11` (3 pts):** Email alerts on status changes.
  5. **`INS-12` (5 pts):** SMS alerts on final decision.
  6. **`INS-13` (8 pts):** Payout breakdown and settlement confirmation screen.

### Quick INVEST Check Summary (After Splitting)

| ID | I | N | V | E | S | T | Note |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---|
| INS-01 | Pass | Pass | Pass | Pass | Pass | Pass | Thin vertical slice; reads policy service mock/API. |
| INS-02 | Pass | Pass | Pass | Pass | Pass | Pass | Core claim creation + validation rules. |
| INS-03 | Pass | Pass | Pass | Pass | Pass | Pass | Can ship independently after INS-02 model exists. |
| INS-04 | Pass | Pass | Pass | Pass | Pass | Pass | Small read-only confirmation view. |
| INS-05 | Pass | Pass | Pass | Pass | Pass | Pass | File type + 10 MB size limit enforced. |
| INS-06 | Pass | Pass | Pass | Pass | Pass | Pass | Preview/delete locked once status leaves `Submitted`. |
| INS-07 | Pass | Pass | Pass | Pass | Pass | Pass | Extra upload path when status is `Info Needed`. |
| INS-08 | Pass | Pass | Pass | Pass | Pass | Pass | Paginated claim list for logged-in user. |
| INS-09 | Pass | Pass | Pass | Pass | Pass | Pass | Clear stage list negotiated with claims ops. |
| INS-10 | Pass | Pass | Pass | Pass | Pass | Pass | Displays adjuster notes read-only. |
| INS-11 | Pass | Pass | Pass | Pass | Pass | Pass | Uses SMTP/email sandbox in staging tests. |
| INS-12 | Pass | Pass | Pass | Pass | Pass | Pass | SMS triggered on Approved / Rejected / Settled only. |
| INS-13 | Pass | Pass | Pass | Pass | Pass | Pass | Larger (8 pts) due to ledger reconciliation check; watch during sprint. |

---

## 5. Acceptance Criteria (Given / When / Then – Claim Registration Stories)

### INS-01 – Verify Active Policy Before Starting a Claim
- **Scenario 1 (Active policy verified):**
  - **Given** policyholder `Ananya Rao` holds an active policy `POL-88421` with date of birth `1992-04-15`,
  - **When** she enters `POL-88421` and `1992-04-15` and clicks `Verify Policy`,
  - **Then** the portal displays her policy type and coverage dates and enables the `Start Claim` button.
- **Scenario 2 (Expired or mismatched policy – Negative):**
  - **Given** policy `POL-10290` expired on `2025-12-31` (or the date of birth does not match),
  - **When** the policyholder submits those details,
  - **Then** the portal blocks claim creation and displays `"No active policy found for these details. Please check and try again."`

### INS-02 – Submit Incident Details to Register a Claim *(Includes Validation Failure)*
- **Scenario 1 (Valid submission):**
  - **Given** the policyholder has verified active policy `POL-88421` covering `2026-01-01` to `2026-12-31`,
  - **When** she selects claim type `Motor`, enters incident date `2026-10-10`, estimated loss `₹24,500`, and a description of at least 20 characters, and clicks `Submit Claim`,
  - **Then** the portal creates a new claim record with status `Submitted`, generates a unique reference ID (e.g. `CLM-2026-00412`), and redirects to the acknowledgement summary.
- **Scenario 2 (Validation failure – missing field & out-of-coverage date):**
  - **Given** the policyholder is on the Claim Registration form for a policy active from `2026-01-01` to `2026-12-31`,
  - **When** she leaves `Estimated Loss Amount` blank and enters incident date `2025-11-05` (before the policy start date), then clicks `Submit Claim`,
  - **Then** the portal does **not** create a claim, keeps her other typed inputs intact, highlights both fields in red, and displays inline errors: `"Estimated loss amount is required"` and `"Incident date must fall within your active policy period"`.

### INS-03 – Save and Resume a Draft Claim
- **Scenario 1 (Save draft):**
  - **Given** the policyholder has filled in claim type `Health` and a partial description on the registration form,
  - **When** she clicks `Save as Draft`,
  - **Then** the portal stores the form with status `Draft` without enforcing final submission validation and shows `"Draft saved"`.
- **Scenario 2 (Resume draft):**
  - **Given** the policyholder has an existing `Draft` claim on her account,
  - **When** she logs back in and opens that draft,
  - **Then** all previously saved fields are pre-filled so she can finish and submit it.

### INS-04 – View Claim Acknowledgement Summary and Reference Number
- **Scenario 1 (Acknowledgement shown after submission):**
  - **Given** claim `CLM-2026-00412` was just submitted successfully,
  - **When** the acknowledgement page loads,
  - **Then** it displays the reference number (`CLM-2026-00412`), policy number, incident date, claim type, estimated loss, status (`Submitted`), and a clear next-step message to upload supporting documents.

---

## 6. Planning Poker Estimation & Outlier Discussion

Deck used: **1, 2, 3, 5, 8, 13**  
Reference benchmark agreed by the team: **`INS-01` (Verify active policy)** = **3 points** (single lookup form, validation, mock policy service integration, and tests).

| ID | Epic | Story Summary | Dev Votes (4 Devs) | Final Pts | Priority | Status |
|---|---|---|---|---:|---|---|
| INS-01 | E1 – Claim Registration | Verify active policy *(Ref Story)* | 3, 3, 3, 3 | 3 | Must Have | Done |
| INS-02 | E1 – Claim Registration | Submit incident details & register claim | 5, 5, 3, 5 | 5 | Must Have | In Review |
| INS-03 | E1 – Claim Registration | Save and resume a draft claim | 3, 2, 3, 3 | 3 | Should Have | In Progress |
| INS-04 | E1 – Claim Registration | View claim acknowledgement summary | 1, 2, 2, 2 | 2 | Must Have | To Do |
| INS-05 | E2 – Document Upload | Upload supporting docs (PDF/JPG/PNG) | 5, 5, 5, 8 | 5 | Must Have | In Progress |
| INS-06 | E2 – Document Upload | Preview & delete docs before review | 3, 3, 3, 2 | 3 | Should Have | To Do |
| INS-07 | E2 – Document Upload | Upload extra requested docs post-review | 5, 5, 3, 5 | 5 | Must Have | To Do |
| INS-08 | E3 – Claim Tracking | View list of submitted claims | 3, 3, 2, 3 | 3 | Must Have | Done |
| INS-09 | E3 – Claim Tracking | View claim status timeline | 5, 5, 5, 5 | 5 | Must Have | To Do |
| INS-10 | E3 – Claim Tracking | View adjuster remarks & rejection reason | 3, 3, 3, 3 | 3 | Should Have | To Do |
| INS-11 | E4 – Settlement Notifications | Email alert on status changes | 3, 2, 3, 3 | 3 | Must Have | To Do |
| INS-12 | E4 – Settlement Notifications | SMS alert on final decision | 5, 3, 5, 5 | 5 | Should Have | To Do |
| INS-13 | E4 – Settlement Notifications | Payout breakdown & settlement screen | 3, 5, 5, **13** | 8 | Must Have | To Do |
| **Total** | | **13 Stories** | | **53** | | |

### Outlier Vote Discussion Recorded — `INS-13` (Votes: `3, 5, 5, 13` → Final: `8`)
- **What happened:** On the first vote for *View payout breakdown and settlement confirmation*, one developer voted `3` (thinking it was just a simple read-only HTML screen), two voted `5`, and our senior backend developer threw a **`13`**.
- **Discussion:**
  - The `13` voter pointed out that approved amount, deductible calculation, and masked bank account details do **not** live in one table—they come from a legacy payout ledger feed that uses inconsistent field formats and requires currency rounding and masking checks for privacy compliance.
  - The `3` voter realized they had assumed the API already returned clean formatted JSON.
  - After checking with the PO, we agreed v1 only reads the settled payload once per day from the ledger staging endpoint (no live bank-transfer polling or PDF tax certificate generation in this story).
- **Re-vote:** Everyone voted again — `8, 8, 8, 5` — and converged on **`8 points`**. We also added a note to verify sample ledger payloads before Sprint 3 planning.

### Backlog Size Totals
- **By Epic:**
  - E1 – Claim Registration: `3 + 5 + 3 + 2` = **13 pts** (4 stories)
  - E2 – Document Upload: `5 + 3 + 5` = **13 pts** (3 stories)
  - E3 – Claim Tracking: `3 + 5 + 3` = **11 pts** (3 stories)
  - E4 – Settlement Notifications: `3 + 5 + 8` = **16 pts** (3 stories)
  - **Total Backlog Size:** `13 + 13 + 11 + 16` = **53 pts** (13 stories)
- **By Priority:**
  - Must Have: 9 stories = **39 pts** (`INS-01, 02, 04, 05, 07, 08, 09, 11, 13`)
  - Should Have: 4 stories = **14 pts** (`INS-03, 06, 10, 12`)
  - Check: `39 + 14 = 53 pts`.
- **By Board Status (`jira_board.csv`):**
  - Done: 2 stories (`6 pts`) — `INS-01`, `INS-08`
  - In Review: 1 story (`5 pts`) — `INS-02`
  - In Progress: 2 stories (`8 pts`) — `INS-03`, `INS-05`
  - To Do: 8 stories (`34 pts`) — `INS-04, 06, 07, 09, 10, 11, 12, 13`
  - Check: `6 + 5 + 8 + 34 = 53 pts` across `13` stories.

### Definition of Done (Attached to JIRA Project)
A story moves to `Done` only when: all Given/When/Then criteria pass; validation and file-type/size error paths are tested; PR is reviewed and merged with CI tests green; sensitive PII (bank account number, DOB) is masked in UI/logs; claims adjuster or PO has accepted the working screen on staging; and the JIRA card has test evidence linked.

See [roles_events_artifacts.md](roles_events_artifacts.md) for the one-page Scrum summary and [jira_board.csv](jira_board.csv) for the board export.

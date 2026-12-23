# Set 3 – Hospital Appointment Booking Application: Product Backlog

## 1. Product Vision Statement

> **For** patients visiting our hospital group's clinics and doctors managing busy OPD schedules, **our Hospital Appointment Booking App** is a mobile application **that** makes it easy to find the right doctor, book or change an appointment slot in under a minute, receive timely visit reminders, and keep clinic calendars accurate in real time. **Unlike** phone-desk booking with long hold times and accidental double bookings, **our app** gives patients 24/7 self-service and helps reception teams cut missed appointments and phone queues.

---

## 2. Stakeholder Mapping

Each stakeholder is mapped to one of the four requested roles: **Product Owner**, **Scrum Master**, **Developer**, or **Customer**.

| Stakeholder | Mapped Role | How They Participate |
|---|---|---|
| Hospital Operations Manager | **Product Owner** | Owns priorities, clinic policies (cancellation cut-off, slot length), and approves completed releases. |
| Delivery Team Agile Coach | **Scrum Master** | Facilitates Scrum ceremonies, removes blockers (e.g., waiting for SMS gateway setup), and protects the sprint. |
| Mobile, Backend, QA & UI/UX Engineers | **Developer** | Design, build, test, and ship working app increments every sprint. |
| IT Security / Privacy Engineer | **Developer** *(cross-functional specialist)* | Advises on and verifies patient data protection, authentication, and safe logging inside the delivery team. |
| Patients & Family Caregivers | **Customer** | End users searching doctors, booking/cancelling slots, and receiving reminders. |
| Clinic Doctors (OPD Physicians) | **Customer** | Internal users managing weekly clinic hours, leave blocks, and viewing their booked appointments. |
| Front-Desk Receptionists | **Customer** | Indirect users who benefit from fewer phone calls, fewer double bookings, and up-to-date schedules. |

---

## 3. Epics and User Stories (13 Stories)

### Epic E1 – Booking (`HSP-E1`)
- **HSP-01:** As a patient, I want to search for doctors by specialty and hospital branch, so that I can find the right doctor near me.
- **HSP-02:** As a patient, I want to view a doctor's qualifications, consultation fee, and open time slots for the next 14 days, so that I can pick a time that suits me.
- **HSP-03:** As a patient, I want to book an available appointment slot for a chosen doctor, so that my consultation time is confirmed without calling reception.
- **HSP-04:** As a patient, I want to see a booking confirmation screen with an appointment ID, doctor name, branch, date, and time, so that I have clear proof of my visit.

### Epic E2 – Rescheduling and Cancellation (`HSP-E2`)
- **HSP-05:** As a patient, I want to view my upcoming and past appointments in one list, so that I can quickly check or manage my scheduled visits.
- **HSP-06:** As a patient, I want to reschedule an upcoming appointment to another open slot with the same doctor, so that I can adjust my visit without cancelling and starting over.
- **HSP-07:** As a patient, I want to cancel an upcoming appointment and optionally give a short reason, so that the slot opens up for another patient.

### Epic E3 – Reminders (`HSP-E3`)
- **HSP-08:** As a patient, I want to receive a reminder notification 24 hours before my appointment, so that I do not forget my visit.
- **HSP-09:** As a patient, I want to receive a short push reminder 2 hours before my visit showing the branch and room/desk note, so that I arrive on time.
- **HSP-10:** As a patient, I want to choose my preferred reminder channel (SMS, email, or push notification), so that alerts reach me the way I prefer.

### Epic E4 – Doctor Schedule Management (`HSP-E4`)
- **HSP-11:** As a doctor, I want to set my weekly clinic availability (days, start/end time, and slot duration), so that patients can only book when I am on duty.
- **HSP-12:** As a doctor, I want to block leave dates or emergency unavailability on my calendar, so that new bookings are stopped and affected appointments are flagged for follow-up.
- **HSP-13:** As a hospital admin, I want to add or update a doctor's profile, specialty, branch, and consultation fee, so that patient search results stay accurate.

---

## 4. INVEST Review & Rewritten Stories

Key: **I** = Independent · **N** = Negotiable · **V** = Valuable · **E** = Estimable · **S** = Small · **T** = Testable

| ID | I | N | V | E | S | T | Review Note |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---|
| HSP-01 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Filter by specialty + branch. |
| HSP-02 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Used as **reference story (2 pts)**. |
| HSP-03 | **Rewrite** | Pass | Pass | Pass | Pass | Pass | Initial draft mixed booking with reminder & rescheduling; rewritten below. |
| HSP-04 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Clear confirmation view with unique appointment ID. |
| HSP-05 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Split into Upcoming / Past tabs. |
| HSP-06 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Atomic swap frees old slot only after new slot holds. |
| HSP-07 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Enforces cancellation cut-off rule (at least 2 hrs prior). |
| HSP-08 | Pass | Pass | Pass | Pass | Pass | **Rewrite** | Initial draft was not testable ("timely reminders"); rewritten below. |
| HSP-09 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Trigger window 2 hrs ±5 min; verifiable with clock stub. |
| HSP-10 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Stores preference per patient account. |
| HSP-11 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Generates open slots (e.g. 15/20/30 min) per day. |
| HSP-12 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Blocks slots and marks existing bookings `Needs Reschedule`. |
| HSP-13 | Pass | Pass | Pass | Pass | Pass | Pass | Ready. Simple admin CRUD with validation. |

### Rewritten Stories (Before → After)

#### Rewrite 1 – `HSP-03` (Failed **Independent** and **Small**)
- **Before:** *"As a patient, I want to book an appointment, reschedule it later, and automatically get SMS reminders so I don't miss my doctor visit."*
- **Why it failed:** Not **Independent** (and too large). It bundled booking, rescheduling, and SMS reminders together—meaning we couldn't release or test booking without building the notification scheduler and calendar edit flow too.
- **After:** *"As a patient, I want to book an available appointment slot for a chosen doctor, so that my consultation time is confirmed without calling reception."*
- **Result:** Booking (`HSP-03`), rescheduling (`HSP-06`), and reminders (`HSP-08`) can now be built, tested, and demoed separately.

#### Rewrite 2 – `HSP-08` (Failed **Testable**)
- **Before:** *"As a patient, I want timely and helpful appointment reminders so the app feels reliable."*
- **Why it failed:** Not **Testable**. What counts as "timely" (a day before? an hour before?) or "helpful"? QA could never write a clear pass/fail test against those words.
- **After:** *"As a patient, I want to receive a reminder notification 24 hours before my appointment, so that I do not forget my visit."*
- **Result:** Specific trigger time (`24 hours before`), clear output (notification containing doctor, date, time, branch), and easy to verify in automated tests.

---

## 5. Acceptance Criteria (Given / When / Then – Booking & Cancellation)

### HSP-03 – Book an Appointment Slot *(Includes "Slot Already Taken" Case)*
- **Scenario 1 (Successful booking):**
  - **Given** Dr. Meera Nair has an open slot on `2026-11-12` at `10:30 AM` at the Central branch,
  - **When** a logged-in patient selects that slot and taps `Confirm Booking`,
  - **Then** the slot is locked and marked `Booked`, an appointment record is created with status `Confirmed` and a unique ID (e.g., `APT-40821`), and the patient is taken to the confirmation screen.
- **Scenario 2 (Slot already taken – Race Condition / Negative):**
  - **Given** a patient opens Dr. Meera Nair's `10:30 AM` slot on `2026-11-12`, and another patient books that exact same slot a second earlier,
  - **When** the first patient taps `Confirm Booking`,
  - **Then** the server rejects the duplicate booking without creating a second appointment, displays `"Sorry, this slot was already taken. Please choose another available time."`, and refreshes the open slot list automatically.

### HSP-04 – Receive Booking Confirmation ID and Summary
- **Scenario 1 (Confirmation details displayed):**
  - **Given** appointment `APT-40821` has just been confirmed,
  - **When** the confirmation screen loads,
  - **Then** it displays the appointment ID (`APT-40821`), doctor name, specialty, branch address, date/time, consultation fee, and buttons for `View My Appointments` and `Done`.

### HSP-07 – Cancel an Appointment with Reason
- **Scenario 1 (Valid cancellation before cut-off):**
  - **Given** the patient has a `Confirmed` appointment scheduled 18 hours from now (before the 2-hour cancellation cut-off),
  - **When** the patient opens the appointment, chooses `"Personal conflict"` as the optional reason, and confirms cancellation,
  - **Then** the appointment status updates to `Cancelled`, the original slot immediately becomes `Available` for other patients, and a cancellation message is displayed.
- **Scenario 2 (Past cut-off or already cancelled – Negative):**
  - **Given** the patient has a `Confirmed` appointment starting in 45 minutes (inside the 2-hour cut-off),
  - **When** the patient tries to cancel it in the app,
  - **Then** the app blocks self-service cancellation and displays `"Appointments within 2 hours of start time cannot be cancelled in the app. Please call the clinic reception desk."`

---

## 6. Business Value vs Effort Prioritisation & Planning Poker

We mapped every story by **Business Value** (patient impact + hospital ops benefit) against **Effort** (Fibonacci story points from Planning Poker). Reference story: **`HSP-02` (View doctor profile & open slots)** = **2 points**.

### Prioritisation Matrix

| Quadrant | Meaning | Stories | Points |
|---|---|---|---:|
| **High Value / Low Effort** *(Quick Wins — Do First)* | Fast to ship, unlocks immediate patient booking value | `HSP-01` (3), `HSP-02` (2), `HSP-04` (2), `HSP-05` (3), `HSP-07` (3) | **13** |
| **High Value / Medium Effort** *(Core Build — Plan Carefully)* | Essential flows with concurrency or scheduling rules | `HSP-03` (5), `HSP-06` (5), `HSP-08` (5), `HSP-11` (5), `HSP-12` (5) | **25** |
| **Medium Value / Low Effort** *(Fill-Ins — Build After Core)* | Nice improvements once core booking works smoothly | `HSP-09` (3), `HSP-10` (2), `HSP-13` (3) | **8** |
| **Low Value / High Effort** *(Defer)* | Out of scope for v1 | AR indoor hospital map, AI symptom checker | — |

Check: `5 + 5 + 3 = 13 stories`; `13 + 25 + 8 = 46 pts`.

### Planning Poker Round & Full Backlog Table

| ID | Epic | Story Summary | Value / Effort | Votes (4 Devs) | Final Pts | Status | Sprint |
|---|---|---|---|---|---:|---|---|
| HSP-01 | E1 – Booking | Search doctors by specialty & branch | High / Low | 3, 3, 2, 3 | 3 | Done | Sprint 1 |
| HSP-02 | E1 – Booking | View doctor profile & open slots *(Ref)* | High / Low | 2, 2, 2, 2 | 2 | Done | Sprint 1 |
| HSP-03 | E1 – Booking | Book an appointment slot (double-book safe) | High / Medium | 5, 5, 8, 5 | 5 | In Review | Sprint 1 |
| HSP-04 | E1 – Booking | Booking confirmation ID & summary | High / Low | 2, 2, 1, 2 | 2 | To Do | Sprint 1 |
| HSP-05 | E2 – Reschedule/Cancel | View upcoming and past appointments | High / Low | 3, 3, 3, 3 | 3 | In Progress | Sprint 2 |
| HSP-06 | E2 – Reschedule/Cancel | Reschedule appointment to open slot | High / Medium | 5, 5, 5, 8 | 5 | To Do | Sprint 2 |
| HSP-07 | E2 – Reschedule/Cancel | Cancel appointment with optional reason | High / Low | 3, 3, 2, 3 | 3 | To Do | Sprint 2 |
| HSP-08 | E3 – Reminders | Send 24-hour appointment reminder | High / Medium | 5, 5, 3, 5 | 5 | To Do | Sprint 3 |
| HSP-09 | E3 – Reminders | Send 2-hour push reminder | Medium / Low | 3, 3, 2, 3 | 3 | To Do | Sprint 3 |
| HSP-10 | E3 – Reminders | Choose reminder channel (SMS/Email/Push) | Medium / Low | 2, 2, 2, 3 | 2 | To Do | Sprint 3 |
| HSP-11 | E4 – Doctor Schedules | Doctor defines weekly clinic availability | High / Medium | 5, 5, 5, 5 | 5 | In Progress | Sprint 2 |
| HSP-12 | E4 – Doctor Schedules | Doctor blocks leave/emergency dates | High / Medium | 5, 8, 5, 5 | 5 | To Do | Sprint 3 |
| HSP-13 | E4 – Doctor Schedules | Admin adds/edits doctor profile & fee | Medium / Low | 3, 3, 3, 2 | 3 | To Do | Sprint 3 |
| **Total** | | **13 Stories** | | | **46** | | |

### Backlog Totals
- **By Epic:**
  - E1 – Booking: `3 + 2 + 5 + 2` = **12 pts** (4 stories)
  - E2 – Rescheduling & Cancellation: `3 + 5 + 3` = **11 pts** (3 stories)
  - E3 – Reminders: `5 + 3 + 2` = **10 pts** (3 stories)
  - E4 – Doctor Schedule Management: `5 + 5 + 3` = **13 pts** (3 stories)
  - **Grand Total:** `12 + 11 + 10 + 13` = **46 pts** (13 stories)
- **By JIRA Board Status (`jira_board.csv`):**
  - Done: 2 stories (`5 pts`) — `HSP-01`, `HSP-02`
  - In Review: 1 story (`5 pts`) — `HSP-03`
  - In Progress: 2 stories (`8 pts`) — `HSP-05`, `HSP-11`
  - To Do: 8 stories (`28 pts`) — `HSP-04, 06, 07, 08, 09, 10, 12, 13`
  - Check: `5 + 5 + 8 + 28 = 46 pts` across `13` stories.

### How Story Points Differ from Hours (In Plain Words)
A **story point** measures **relative size**—combining effort, complexity, and uncertainty—compared to our reference story (`HSP-02` = 2 pts). An **hour** measures **wall-clock time** for a specific person.

- A senior developer might code `HSP-03` in 6 hours while a fresher takes 14 hours, so estimating in hours causes arguments over *who* gets assigned the card.
- In points, `HSP-03` is a **5** for the *whole team* because it has extra complexity (preventing double bookings when two people tap the same slot at once) and more testing than `HSP-02`.
- Over 2–3 sprints, the team learns its **velocity** (average points completed per sprint) naturally without trying to force a fake "1 point = 4 hours" conversion rule.

See [dor_dod.md](dor_dod.md) for the DoR/DoD checklists and [jira_board.csv](jira_board.csv) for the board export.

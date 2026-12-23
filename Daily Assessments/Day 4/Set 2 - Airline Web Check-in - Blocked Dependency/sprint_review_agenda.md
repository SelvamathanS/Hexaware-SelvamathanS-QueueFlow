# Set 2 - Sprint Review Agenda & Demo Script (Airline Web Check-in)

**Duration:** 60 minutes  
**Environment:** Staging (`web-checkin-staging.internal`)  
**Attendees:** Product Owner, Development Team (6), Scrum Master, Airline Ops Stakeholder, Payments Lead  

---

## 1. Timed Sprint Review Agenda

| Time | Duration | Segment | Owner | Purpose |
| --- | :---: | --- | --- | --- |
| 00:00 – 00:05 | 5 min | Welcome & Sprint Goal recap | Scrum Master | State committed `26` pts, Sprint Goal, and which items are **Done** (`21` pts) vs **Blocked** (`5` pts). |
| 00:05 – 00:10 | 5 min | Quick check-in flow context & sandbox note | Product Owner | Mention `IMP-201` upfront so stakeholders know why live payment checkout is paused. |
| 00:10 – 00:35 | 25 min | Live demo of Done stories against Acceptance Criteria | Dev & QA Team | Demo `CHK-201`, `CHK-202`, `CHK-203`, `CHK-205`, and `CHK-206` end-to-end on staging. |
| 00:35 – 00:43 | 8 min | `CHK-204` status (NOT demoed live) & UX feedback | Backend Lead & PO | Clearly state live payment cannot be demoed; optionally show seat-upgrade picker + stubbed response strictly for UX feedback. |
| 00:43 – 00:55 | 12 min | Stakeholder Q&A & backlog impact | PO & Attendees | Gather feedback, confirm `CHK-204` carryover decision, preview split international check-in stories (`CHK-301A`–`D`). |
| 00:55 – 01:00 | 5 min | Wrap-up & next steps | Scrum Master | Confirm action items, vendor escalation ETA, and next Sprint Planning date. |

---

## 2. Step-by-Step Demo Script Mapped to Acceptance Criteria

### `CHK-201`: PNR & Last-Name Booking Lookup (3 pts — DONE)
| Step | Action | Expected Result (AC Check) |
| --- | --- | --- |
| 1 | Enter valid PNR `AI4K92` and last name `SHARMA`. | Retrieves passenger list, flight number, route, and departure time within 2 seconds. |
| 2 | Enter valid PNR with wrong last name `GUPTA`. | Shows generic *"Booking not found. Check PNR and last name."* without leaking passenger data. |
| 3 | Submit empty form. | Inline validation blocks submission and highlights required fields. |

### `CHK-202`: Passenger Details & Passport/ID Validation (5 pts — DONE)
| Step | Action | Expected Result (AC Check) |
| --- | --- | --- |
| 1 | Leave phone/email blank and click Continue. | Shows field-level error messages and prevents moving forward. |
| 2 | Enter an invalid/expired ID number format. | Rejects input with clear correction hint. |
| 3 | Enter valid contact details and government ID; save. | Confirmation checkmark appears and state persists on page refresh. |

### `CHK-203`: Standard Seat Map & Free Seat Selection (5 pts — DONE)
| Step | Action | Expected Result (AC Check) |
| --- | --- | --- |
| 1 | Open seat map for single-leg domestic flight. | Occupied seats are disabled; free standard seats show clear legend/colors. |
| 2 | Select free seat `14C` and confirm. | Seat `14C` is assigned and held under passenger name. |
| 3 | Open same seat in second browser session. | Seat `14C` appears unavailable (10-minute seat lock works). |

### `CHK-205`: Baggage Allowance Display & Add Extra Bag (3 pts — DONE)
| Step | Action | Expected Result (AC Check) |
| --- | --- | --- |
| 1 | View baggage summary for Economy saver PNR. | Displays `15 kg` checked + `7 kg` cabin allowance accurately from fare rules. |
| 2 | Select `+5 kg` extra bag option. | Displays tax-inclusive price with GST tooltip breakdown (`IMP-203` decision). |
| 3 | Remove the selected add-on. | Total resets cleanly back to `0` extra charge. |

### `CHK-206`: Mobile Boarding Pass PDF & QR Code Generation (5 pts — DONE)
| Step | Action | Expected Result (AC Check) |
| --- | --- | --- |
| 1 | Click **Download Boarding Pass**. | Generates PDF showing passenger name, flight, date, gate placeholder, and seat `14C`. |
| 2 | Scan QR code using QA IATA test scanner app. | Decodes matching PNR, seat number, and flight code cleanly. |
| 3 | Open view on mobile viewport (375 px width). | Layout stays readable without horizontal scrolling. |

---

### `CHK-204`: Paid Seat-Upgrade Selection & Payment Checkout (5 pts — **BLOCKED / NOT DEMOED**)

- **What could NOT be demoed:** Live payment authorization, card decline retry flow, and payment webhook confirmation against the payment-gateway sandbox (`IMP-201` — HTTP 503 & expired TLS cert).
- **What we can optionally show (labeled clearly):** The seat-upgrade selection UI (`2A` extra-legroom seat) and a brief **mocked** checkout screen solely to gather UI/copy feedback from stakeholders.
- **Status stated plainly:** `CHK-204` is **NOT counted as Done** in this sprint (`0` points counted toward velocity until live sandbox + QA verification pass). It carries over as top priority once the vendor restores the sandbox.

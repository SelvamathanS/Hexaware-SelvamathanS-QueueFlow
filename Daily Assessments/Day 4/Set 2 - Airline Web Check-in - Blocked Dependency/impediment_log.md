# Set 2 - Impediment Log (Airline Web Check-in)

Active and tracked impediments for the current sprint, centered on the mid-sprint payment-gateway sandbox outage affecting `CHK-204`.

---

## Primary Blocker Details (`IMP-201`)

| Field | Detail |
| --- | --- |
| **ID** | IMP-201 |
| **Raised Date** | Day 4 (10:15 IST / 04:45 GMT) |
| **Affected Story** | `CHK-204` — Paid seat-upgrade selection & payment checkout (5 pts) |
| **Description** | External payment-gateway sandbox (`sandbox-pay.vendor.example`) is returning `HTTP 503 Service Unavailable` and an expired test TLS certificate error. End-to-end payment authorization, decline handling, and webhook callbacks cannot be verified. |
| **Impact** | Blocks final integration tests, QA sign-off, and live Sprint Review demo for `CHK-204` (5 pts, ~19% of committed 26 pts). Core free check-in flows (`CHK-201`–`CHK-203`, `CHK-205`, `CHK-206`) remain unaffected. |
| **Owner** | Arun Nair (Backend Lead) — technical follow-up; Scrum Master — escalation & tracking |
| **Escalation Path** | **L1 (Hour 0–4):** Vendor support portal P1 ticket + status-page check.<br>**L2 (Hour 4–12):** Vendor Account Manager + Airline Platform Ops Lead.<br>**L3 (Day 5+):** Payments Engineering Director & Vendor Escalation Manager (SLA breach review / alternate sandbox tenant request). |
| **Expected Resolution** | Vendor ETA requested within **48 hours** (Day 6 afternoon). If unresolved by Day 6 noon, `CHK-204` will be formally flagged as carried over to next sprint rather than marked Done on mocked results. |
| **Status** | **Open — Escalated to L2** (Mock workaround active) |

### How the Scrum Master Removes the Impediment & Keeps the Team Productive

1. **Immediate triage (within 30 minutes):** Confirmed whether the issue was local firewall/cert config vs vendor outage before opening the ticket—saved back-and-forth with L1 support.
2. **Parallel escalation track:** Took over vendor follow-up, status updates, and PO/stakeholder communication so developers weren't pulled into repeated status meetings.
3. **Unblock coding with a contract stub:** Agreed with Backend Lead to introduce a local `WireMock` payment-gateway adapter matching the vendor OpenAPI spec (simulating `APPROVED`, `DECLINED`, and `TIMEOUT` responses). This kept seat-upgrade UI, seat-lock rollback, and unit tests moving forward—clearly tagged `mock-only` so nobody confuses mocked runs with real Done criteria.
4. **Reallocate idle capacity safely:** Moved QA engineer and 1 frontend developer onto `CHK-205` (baggage selector) and `CHK-206` (boarding pass QR/PDF) so all unblocked sprint stories finish early with zero idle time.
5. **Protect transparency:** Flagged `CHK-204` risk clearly in the Sprint Review agenda and async stand-up notes so stakeholders see early warning instead of a Day 8 surprise.

---

## Other Sprint Impediments

| ID | Raised | Description | Affected Story | Impact | Owner | Escalation / Resolution | Status |
| --- | :---: | --- | --- | --- | --- | --- | :---: |
| IMP-202 | Day 2 | Staging reservation test data had only 3 domestic PNRs available, causing test-booking clashes between frontend and QA. | CHK-201, CHK-203 | Minor rework when one test checked in a PNR another tester needed. | Deepa (QA) | Added a reset script generating 20 fresh domestic PNRs before each automated test run. | Resolved (Day 3) |
| IMP-203 | Day 5 | Ambiguity on whether extra-baggage prices shown in `CHK-205` should include GST or display tax separately. | CHK-205 | Delayed final UI label copy by ~3 hours. | Product Owner | PO confirmed tax-inclusive total with a small info tooltip breaking down base fare + GST. | Resolved (Day 5) |

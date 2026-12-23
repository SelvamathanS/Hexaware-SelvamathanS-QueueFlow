# Set 3 – Definition of Ready (DoR) & Definition of Done (DoD)

**Project:** Hospital Appointment Booking Application  
Each list has 7 practical checks the team follows before starting a story and before closing it on the JIRA board.

## Definition of Ready (DoR) — 7 Checklist Items

- [ ] Story is written in `As a ... I want ... so that ...` format naming a real role (patient, doctor, or hospital admin).
- [ ] Passed INVEST check — independent enough to build on its own and small enough to finish within one 2-week sprint.
- [ ] Acceptance criteria are written in Given / When / Then format, including failure cases like `'slot already taken'` or late cancellation where needed.
- [ ] Business rules confirmed with Hospital Operations (e.g., 2-hour cancellation cut-off, slot duration options, reminder timing).
- [ ] Screen wireframe or navigation flow attached if the story changes the mobile UI.
- [ ] External dependencies called out (e.g., push notification/SMS sandbox credentials or doctor seed data).
- [ ] Estimated in Planning Poker using Fibonacci points and prioritised on the Value vs Effort board.

## Definition of Done (DoD) — 7 Checklist Items

- [ ] All Given / When / Then acceptance criteria pass on the staging build.
- [ ] Edge cases tested — including concurrent double-booking check (`'slot already taken'`), past-cut-off cancellation block, and invalid schedule overlaps.
- [ ] Automated unit and API tests written and passing in CI without disabling existing tests.
- [ ] Code reviewed and approved via pull request by at least one other developer.
- [ ] Patient privacy checked — no phone numbers, health reasons, or booking details leaked in public endpoints or plain-text logs.
- [ ] Tested on both Android and iOS screen sizes (or responsive mobile emulator sizes) with readable error messages.
- [ ] Product Owner verified the working flow and the JIRA ticket is updated with test notes and moved to `Done`.

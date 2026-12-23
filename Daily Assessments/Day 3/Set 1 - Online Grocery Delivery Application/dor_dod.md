# Set 1 – Definition of Ready (DoR) & Definition of Done (DoD)

**Project:** Online Grocery Delivery Application  
These checklists sit right next to the JIRA board so the team applies the same quality bar before pulling a story into a sprint and before calling it `Done`.

## Definition of Ready (DoR) — Before a Story Enters a Sprint

- [ ] Written in `As a ... I want ... so that ...` format with a clear customer or store role.
- [ ] Reviewed against INVEST — independent enough to ship alone and small enough to finish inside one sprint (8 pts or less).
- [ ] Acceptance criteria written in Given / When / Then format, covering at least one edge or negative case where relevant.
- [ ] Mockup, wireframe, or basic UI notes attached if the story changes a screen.
- [ ] External dependencies identified (for example, UPI sandbox credentials or SMS provider API keys).
- [ ] Estimated by the team in Planning Poker using Fibonacci points.
- [ ] Prioritised in the Product Backlog by the Product Owner (MoSCoW tag set).

## Definition of Done (DoD) — Before a Story Moves to `Done`

- [ ] Code implements all acceptance criteria and follows the team's coding standards (linting and formatting pass).
- [ ] Peer code review completed and approved via pull request with no unresolved comments.
- [ ] Automated unit and API integration tests written and passing in CI (no skipped failing tests).
- [ ] Checked manually on staging with both happy-path and negative/error scenarios (e.g. out-of-stock item, invalid promo code, failed payment).
- [ ] Responsive layout checked on mobile viewport and desktop browser.
- [ ] No sensitive data (raw card numbers, full rider phone numbers, or API secrets) exposed in logs or API responses.
- [ ] Product Owner verified the working feature during or before Sprint Review and accepted it.
- [ ] JIRA card updated with PR link, test notes, and final status set to `Done`.

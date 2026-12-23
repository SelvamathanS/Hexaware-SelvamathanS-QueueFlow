# Set 3 - Velocity Calculation, Retrospective & Automation Note

*(Scenario outcome: Product Owner agreed with Option A from [change_impact.md](change_impact.md) — deferring the `certificate download` feature to Sprint 7 to protect the Sprint 6 Goal. Below is the end-of-sprint completion table.)*

---

## 1. Sprint Velocity Calculation (Handling 80% Done Work)

*(Supplied end-of-sprint completed-points table for Sprint 6 — 30 pts committed)*

| ID | User Story | Planned Pts | Completion Status | Points Counted Toward Velocity |
| --- | --- | :---: | --- | :---: |
| ELP-301 | Video player resume-from-last-position | 5 | 100% — **Done** (passed QA & deployed to staging) | **5** |
| ELP-302 | Module quiz engine with instant scoring | 8 | 100% — **Done** | **8** |
| ELP-303 | Course progress bar & lesson completion API | 5 | 100% — **Done** | **5** |
| ELP-304 | Learner dashboard showing % complete cards | 5 | **80% — In Progress (NOT Done)** *(UI edge case & QA pending after API contract delay)* | **0** |
| ELP-305 | Automated course-completion email notification | 3 | 100% — **Done** | **3** |
| ELP-306 | Bookmark / save lesson for later | 2 | 100% — **Done** | **2** |
| ELP-307 | Shareable course completion badge tooltip | 2 | 100% — **Done** | **2** |
| **Total** | | **30** | **6 Done, 1 Carryover** | **25 points** |

### Exact Velocity Arithmetic

- **Committed points:** `5 + 8 + 5 + 5 + 3 + 2 + 2 = 30 points`
- **Official Sprint 6 Velocity (Done stories only):** `5 + 8 + 5 + 0 + 3 + 2 + 2 = 25 points`
- **Wrong "partial credit" calculation (DO NOT use):** `25 + (0.80 × 5) = 25 + 4 = 29 points`

### Why Partially Done Work Counts as **0 Points**

In Scrum, a story is binary for velocity: it is either **Done** (meets the full Definition of Done and is potentially shippable) or **Not Done** (`0` points):

1. **Not usable by learners yet:** An 80%-done dashboard still has untested edge cases and cannot be released cleanly to production.
2. **Last 20% often hides the biggest bugs:** Integration failures, QA defects, and review rework usually sit in that final stretch.
3. **Keeps velocity forecasting honest:** Counting `4` fake points would make velocity look like `29` instead of `25`, causing the team to over-commit again next sprint.
4. **No double-counting on carryover:** `ELP-304` moves to Sprint 7. When the remaining work is completed in Sprint 7, the team counts the full `5` points once (in Sprint 7 only)—and during Sprint 7 capacity planning they simply note that only ~20% of the effort remains.

---

## 2. Sprint 6 Retrospective (Start – Stop – Continue)

| Start | Stop | Continue |
| --- | --- | --- |
| Require external API contracts (or signed-off OpenAPI mocks) **before** pulling dependent stories into a sprint. | Allowing mid-sprint feature requests (like Day 6 certificate download) to be discussed informally without running a written impact/swap check first. | Using vertical MVP slicing when estimating new requests so urgent needs can be scoped honestly. |
| Run a quick Day 5 mid-sprint risk check on any story still missing dependencies or external specs. | Treating "coding finished / 80% done" stories as nearly complete during stand-ups before QA and PR checks pass. | Raising blockers immediately in stand-up and pairing devs/frontend on provisional stubs to reduce idle wait time. |
| Share a short release-readiness summary with PO on Day 7 so stakeholders know early what will land cleanly. | Waiting until the last two days of the sprint to run full integration testing on staging. | Protecting core Sprint Goal stories first before picking up lower-priority polish items. |

---

## 3. Three SMART Action Items

| # | Action Item (Summary) | S — Specific | M — Measurable | A — Achievable | R — Relevant | T — Time-bound | Owner |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Add an API-contract gate to Definition of Ready | Update the team's DoR checklist in Jira/Confluence to require a link to an agreed OpenAPI/JSON sample contract for every story that calls another team's API. | `100%` of cross-team stories brought into Sprint 7 have an attached contract link or approved mock before Sprint Planning ends. | Takes ~30 min to update checklist and review in refinement. | Directly prevents another `ELP-304` Day 6 API-contract block and carryover. | Complete before **Sprint 7 Planning (Day 1 of Sprint 7)**. | Scrum Master & Nikhil |
| 2 | Standardize mid-sprint change intake form | Create a 5-line Markdown/Jira template capturing effort, swap candidate, Sprint Goal impact, and PO approval for any request arriving after Day 2. | `100%` of mid-sprint change requests in the next 2 sprints use the template before work starts. | Simple reusable template based directly on `change_impact.md`. | Keeps future urgent launch requests transparent and prevents unestimated scope creep. | Draft & publish by **end of Day 2 of Sprint 7**; track across Sprints 7–8. | Product Owner & Scrum Master |
| 3 | Shift staging integration checks earlier | Schedule automated staging integration smoke tests to run nightly starting Day 3 of the sprint instead of waiting until Days 9–10. | At least `1` green integration run recorded on Days 3, 5, 7, and 9 in CI logs; reduce late-sprint bug spillovers to `<= 1` ticket. | Existing test suite only needs a cron trigger in CI workflow. | Catches cross-service defects early so fewer stories stall at 80% done on Day 10. | Live in CI pipeline by **Day 5 of Sprint 7**. | QA Engineer & DevOps Buddy |

---

## 4. How Automation Supports the Definition of Done

Automation makes the team's Definition of Done fast, repeatable, and objective rather than relying on manual memory at the end of the sprint:

- **Unit tests:** Automatically verify business rules (quiz scoring, video resume timestamps, completion % math) on every push. If coverage drops below the agreed target or any test fails, the PR stays blocked.
- **Linting & formatting (`ruff` / `flake8` / `eslint`):** Catch unused imports, style mismatches, and common bug patterns within seconds so peer reviewers can focus on logic and edge cases instead of formatting nitpicks.
- **CI pipeline gates:** Every pull request automatically runs **install → lint → unit tests → integration tests (with stubs) → build check**. Branch protection prevents merging red code into `main` and automatically deploys green builds to staging—keeping the increment genuinely shippable every day instead of discovering broken builds on Day 10.

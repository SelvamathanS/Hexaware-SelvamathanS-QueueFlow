# Set 3 - Mid-Sprint Change Impact Analysis (Day 6: Certificate Download)

**Request:** On **Day 6 of a 10-day sprint**, the Product Owner asked to add a **"certificate download"** feature for an upcoming launch.  
**Context:** Team velocity is **30 pts**. Only **4 working days remain** (Days 7–10, ~40% of total sprint time). One high-priority story (`ELP-304`) is also currently slowed by a missing Analytics API contract.

---

## 1. Effort Estimate (Full Request vs. MVP Slice)

| Scope Option | What's Included | Estimated Effort | Can It Fit in 4 Days? |
| --- | --- | :---: | --- |
| **Full Feature (`ELP-312-FULL`)** | Custom certificate templates, instructor signature upload, public QR verification URL, audit log, bulk admin regeneration, PDF download | **8 pts** | **No** — too large, touches multiple services, high risk of breaking ongoing work (`ELP-302`, `ELP-303`, `ELP-304`) |
| **MVP Slice (`ELP-312-MVP`)** | Single fixed PDF template generated when `ELP-303` reports 100% completion (learner name, course title, completion date) + Download button + unit/integration tests | **5 pts** | **Tight / Conditional** — only feasible if 5 pts of unstarted work are swapped out *and* `ELP-303` merges by Day 7 morning |

---

## 2. What Can Be Swapped Out vs. What Must Stay

### Safe Swap Candidates (Not Started Yet on Day 6)

| Story | Points | Impact if Deferred to Next Sprint |
| --- | :---: | --- |
| `ELP-305` — Automated course-completion email notification | 3 | Medium — Sprint Goal says "completion confirmation"; if certificate download is chosen instead, learners still get confirmation via the certificate button (PO must approve wording tweak). |
| `ELP-306` — Bookmark / save lesson for later | 2 | Low — nice-to-have convenience, unrelated to launch or Sprint Goal. |
| **Total Swap Available** | **5 pts** | **Exact 1-for-1 swap for `ELP-312-MVP` (5 pts)** |

*(Alternative smaller swap: `ELP-306` (2) + `ELP-307` (2) = 4 pts — still leaves a +1 pt gap, which adds unnecessary pressure.)*

### Protected Stories (Must NOT Be Removed)

- `ELP-301` — Video resume (`5` pts)
- `ELP-302` — Module quiz engine (`8` pts)
- `ELP-303` — Course progress & completion API (`5` pts — **required dependency** for certificate generation anyway!)
- `ELP-304` — Learner dashboard (`5` pts — core launch view, already partly built)

### What MUST Wait for Next Sprint (`ELP-313`, ~8 pts backlog)

- Custom certificate template designer / branding variations
- Public QR code verification page for employers
- Instructor digital signature management
- Multi-language certificate rendering
- Admin bulk certificate regeneration / email attachment

---

## 3. How the Sprint Goal Is Protected

1. **Zero silent additions (equal-point trade-off rule):** Nothing enters Sprint 6 without removing an equal amount of unstarted work. Adding 5–8 pts on Day 6 *on top of* 30 pts would overload the team and leave multiple stories half-done.
2. **Core learning flow comes first:** Developers finish `ELP-302` (quiz) and `ELP-303` (progress API) before anyone touches certificate code — you can't issue a valid completion certificate if completion tracking isn't reliable.
3. **Hard scope freeze after Day 6:** Once the PO picks Option A or Option B below, no more Sprint 6 changes are accepted.
4. **No Definition of Done shortcuts:** Even an MVP certificate PDF must pass unit tests, integration checks, code review, and staging QA (no skipping tests to chase a launch date).

---

## 4. Final Recommendation

| Option | Decision | Risk | Recommended? |
| --- | --- | :---: | :---: |
| **Option A (Recommended)** | **Defer entire certificate feature to Sprint 7** (build full refined story cleanly starting Day 1 of next sprint with `ELP-303` already live and tested). | Low | **Yes — safest default** |
| **Option B (Conditional fallback)** | Take **`ELP-312-MVP` (5 pts) ONLY** if the external launch date truly cannot move by 1 sprint, swapping out **`ELP-305` (3) + `ELP-306` (2) = 5 pts**. Update Sprint Goal phrasing with PO sign-off. | Medium-High *(depends on `ELP-303` & `ELP-304` API contract)* | Only if launch date is legally/contractually fixed |

**Recommendation summary:** Tell the PO clearly that the **full feature cannot fit safely** in 4 days. Recommend **Option A (Sprint 7)** so Sprint 6 finishes cleanly and `ELP-304` recovers from the API contract blocker. Offer **Option B (5-pt single-template MVP)** strictly as a business-approved trade-off where `ELP-305` and `ELP-306` move to Sprint 7.

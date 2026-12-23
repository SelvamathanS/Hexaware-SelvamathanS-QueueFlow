# Set 3 - E-Learning Platform - Scope Change Handling (Sprint Plan & Stand-Up)

**Team:** E-Learning Product Team (5 developers + 1 QA)  
**Sprint:** Sprint 6 (10 working days; currently on **Day 6**)  
**Historical Velocity:** **30 story points**  

*(Note: The assignment refers to a supplied backlog. A realistic e-learning sample backlog summing to exactly 30 points is shown below so every planning and swap decision is clear.)*

---

## 1. Supplied Backlog & Sprint Plan (30 Points)

| ID | User Story | Priority | Points | Selected? | Reason |
| --- | --- | --- | :---: | :---: | --- |
| ELP-301 | Video player resume-from-last-position | High | 5 | Yes | Core learner experience |
| ELP-302 | Module quiz engine with instant scoring | High | 8 | Yes | Core assessment feature |
| ELP-303 | Course progress bar & lesson completion API | High | 5 | Yes | Backbone for progress & certificates |
| ELP-304 | Learner dashboard showing enrolled courses & % complete | High | 5 | Yes | Main student landing view |
| ELP-305 | Automated course-completion email notification | Medium | 3 | Yes | Confirms course finish |
| ELP-306 | Bookmark / save lesson for later | Medium | 2 | Yes | Small convenience feature |
| ELP-307 | Shareable course completion badge tooltip | Low | 2 | Yes | Small polish item to reach 30 pts |
| ELP-308 | Discussion forum threaded replies | Medium | 8 | No | Deferred to next sprint |
| ELP-309 | Admin promo coupon generator | Low | 5 | No | Not needed for learner launch |
| ELP-310 | Dark mode toggle for course reader | Low | 3 | No | Nice-to-have |
| ELP-311 | Weekly learner leaderboard widget | Low | 5 | No | Lower priority |

**Total committed:** `5 + 8 + 5 + 5 + 3 + 2 + 2 = 30 points` (matches team velocity of **30 pts**).

### Sprint Goal

> By the end of Sprint 6, learners can resume course videos where they left off, complete module quizzes with instant scoring, track their course progress accurately on the learner dashboard, and receive confirmation when reaching 100% — with core end-to-end automated tests passing in staging.

**Measurability:** `ELP-301` through `ELP-304` (`23` pts — core learning & progress flow) and `ELP-305` (`3` pts — completion confirmation) are **Done** and demoable on staging with zero Sev-1/Sev-2 defects.

---

## 2. Day 6 Daily Stand-Up (Blocked Developer + Scrum Master Follow-Up)

### Blocked Developer Statement

**Nikhil Rao (Backend / Integration Developer):**
- **Yesterday:** Completed the core `ELP-303` completion-percentage calculation logic and pushed the PR for review.
- **Today:** Planned to wire `ELP-304` (learner dashboard summary endpoint) and `ELP-305` (completion event trigger) to the LMS Analytics service.
- **Impediment:** I am **blocked** because the `completion-events` API contract from the LMS Analytics team is missing — I don't have the final JSON field names, auth header format, or HTTP error codes, so I can't finalize integration or write contract tests.

*(Brief team response during stand-up:)*
- **Anjali (Frontend Dev):** *"While we wait for the real contract, I can pair with you for 15 minutes after stand-up to check what fields the dashboard cards expect so our stub matches the UI."*

### Scrum Master's Concrete Follow-Up Action

The Scrum Master does **not** solve it inside the 15-minute stand-up; instead, they take ownership right after the call:

1. **Immediate post-stand-up huddle (9:30–9:45 AM):** Confirm the exact 4 questions Nikhil needs answered (`event_id`, timestamp format, auth token header, retry/error codes) so nothing gets missed.
2. **Direct escalation to Analytics Tech Lead (by 10:00 AM):** Send a short message with those exact questions and book a 15-minute working call before lunch — log the blocker in the sprint impediment board with **Owner: Scrum Master**, **Target ETA: End of Day 6**.
3. **Unblock work with a provisional stub (by 11:30 AM):** Have Nikhil and Anjali define a draft OpenAPI mock contract for `ELP-304` so dashboard integration and unit tests can proceed today instead of idling. Clearly mark integration tests as *"pending real contract check"* until Analytics signs off.
4. **Risk visibility:** Note in the afternoon Slack update that `ELP-304` (`5` pts) is at carryover risk if the real contract arrives after Day 7 noon — alerting the Product Owner early (especially important while the PO is also asking about the new certificate download feature).

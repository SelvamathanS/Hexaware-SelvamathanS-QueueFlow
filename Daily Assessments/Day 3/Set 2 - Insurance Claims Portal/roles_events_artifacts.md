# Set 2 – Scrum Roles, Events, and Artifacts (One-Page Note)

**Project:** Insurance Claims Portal  
This note summarises how our team actually uses Scrum roles, events, and artifacts on this portal—kept short and practical rather than textbook definitions.

## 1. Scrum Roles

- **Product Owner (Claims Operations Lead):** Sets priority for the portal (for example, putting policy verification and claim registration ahead of SMS alerts), writes business rules for claim types and deductible display, and decides whether a finished increment meets customer needs.
- **Scrum Master:** Keeps the 2-week cadence smooth, coaches the team on vertical slicing and Planning Poker, protects the sprint from random mid-sprint requests, and chases blockers like legacy policy API access or email/SMS test keys.
- **Developers (Backend, Frontend, QA, UX):** Build, test, and integrate the portal features together. No separate "hand-off over the wall" to QA—test cases for validation failures and oversized files are written in the same sprint as the feature.

## 2. Scrum Events (2-Week Sprint)

| Event | Timebox | What We Actually Do on This Project |
|---|---|---|
| **The Sprint** | 2 weeks | Fixed cycle ending with a working, testable slice of the claims portal on staging. |
| **Sprint Planning** | ~2 hours | Pick top-priority Ready stories (e.g., `INS-01`, `INS-02`, `INS-08`), set a clear Sprint Goal (*"Let a verified user lodge a claim and see it in their list"*), and outline tasks. |
| **Daily Scrum** | 15 mins | Developers sync on progress toward the Sprint Goal and flag blockers right away (e.g., *"File upload S3 bucket permissions are still pending"*). |
| **Sprint Review** | ~1 hour | Demo the working portal to claims adjusters and stakeholders—collect feedback on wording, missing fields, or confusing status names and update the backlog. |
| **Sprint Retrospective** | ~45 mins | Team talks honestly about how the sprint went (e.g., why `INS-13` surprised us in estimation) and picks 1–2 concrete improvements for the next sprint. |

## 3. Scrum Artifacts & Commitments

- **Product Backlog** *(Commitment: **Product Goal**)*: The single ordered list of 13 stories (53 points) across Claim Registration, Document Upload, Claim Tracking, and Settlement Notifications. Product Goal: *Launch a self-service portal where policyholders can file, document, and track claims end-to-end without calling a branch.*
- **Sprint Backlog** *(Commitment: **Sprint Goal**)*: The subset of stories pulled into the current 2-week sprint plus the dev/test tasks needed to deliver them. Visible on our JIRA board (`To Do → In Progress → In Review → Done`).
- **Increment** *(Commitment: **Definition of Done**)*: The tested, working portal software produced by the end of each sprint. Nothing counts as part of the increment unless it passes the DoD (peer review, CI tests green, validation/error cases checked, PII masked, and PO acceptance).

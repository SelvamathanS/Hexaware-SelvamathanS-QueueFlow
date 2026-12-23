# Set 2 - Written Async Stand-Up (Distributed Team: IST & GMT)

**Time zones:** Bengaluru — **IST (UTC+5:30)** | London — **GMT (UTC+0)** *(5.5-hour offset)*  
**Channel:** `#team-web-checkin-standup` (posted daily by **10:00 GMT / 15:30 IST**)  
**Sprint Day:** Day 5 (day after payment-gateway sandbox went down)

---

## 1. Asynchronous Stand-Up Thread

**Arun Nair (Backend Lead — Bengaluru, IST)** · *14:20 IST / 08:50 GMT*
- **Yesterday:** Confirmed vendor sandbox outage is HTTP 503 + expired cert (`IMP-201`). Added a local `WireMock` adapter covering `APPROVED`, `DECLINED`, and `TIMEOUT` cases so upgrade logic stays testable.
- **Today:** Finish webhook signature verification unit tests and follow up on L2 vendor ticket `#PG-88412`.
- **Blocker / Need:** Real payment sandbox still unavailable. Will post an update by 17:00 IST / 11:30 GMT.

**Sarah Jenkins (Frontend Dev — London, GMT)** · *09:05 GMT / 14:35 IST*
- **Yesterday:** Finished `CHK-203` seat-lock UI refresh fix and passed code review.
- **Today:** Start `CHK-205` extra-bag selector UI using the GST-inclusive tooltip wording PO approved yesterday.
- **Blocker / Need:** `@Rohan` — can you confirm the exact JSON key name for `gstAmount` in the baggage response?

**Rohan Mehta (Backend Dev — Bengaluru, IST)** · *14:48 IST / 09:18 GMT*
- **Yesterday:** Closed out `CHK-205` fare-rules mapping endpoint and resolved PR comments on `CHK-201`.
- **Today:** Reply to `@Sarah` with OpenAPI snippet (`taxBreakdown.gstAmount`), then pair with Deepa on `CHK-206` QR payload formatting.
- **Blocker / Need:** None.

**Claire Davies (Frontend Dev — London, GMT)** · *09:25 GMT / 14:55 IST*
- **Yesterday:** Completed mobile responsive layout for `CHK-206` boarding pass preview.
- **Today:** Hook up PDF download button and run visual checks on Safari + Chrome mobile viewports.
- **Blocker / Need:** Waiting on final seat-upgrade badge color from PO before styling the `2A` card (low urgency — not blocking `CHK-206`).

**Deepa Krishnan (QA / Automation — Bengaluru, IST)** · *15:05 IST / 09:35 GMT*
- **Yesterday:** Passed regression tests for `CHK-201` and `CHK-202` in staging using the new 20-PNR reset script.
- **Today:** Execute `CHK-203` two-browser seat-lock tests and scan sample `CHK-206` QR codes once Rohan pushes the payload update.
- **Blocker / Need:** `CHK-204` end-to-end payment tests stay paused until `IMP-201` clears; leaving them marked *Blocked* in TestRail.

**David Patel (Backend / DevOps — London, GMT)** · *09:42 GMT / 15:12 IST*
- **Yesterday:** Checked outbound TLS config to verify `IMP-201` is strictly on vendor side, not our proxy.
- **Today:** Add staging smoke test check for boarding pass PDF endpoint and keep an eye on vendor status page.
- **Blocker / Need:** None.

**Scrum Master Summary** · *10:02 GMT / 15:32 IST*
- **Key progress:** `CHK-201`, `CHK-202`, and `CHK-203` are on track / closing today; team successfully pivoted effort onto `CHK-205` and `CHK-206`.
- **Active action:** Escalated `IMP-201` to L2 (Vendor Account Manager + Platform Ops). Quick **10-minute optional sync** at `10:15 GMT / 15:45 IST` only for `@Arun`, `@David`, and PO to agree on the Day 6 cutoff for `CHK-204`.
- **Answered in-thread:** `@Rohan` answered `@Sarah`'s `gstAmount` question — no live call needed for the rest of the team.

---

## 2. Async Written Stand-Up vs. Live Stand-Up

| Aspect | Async Written Stand-Up | Live Stand-Up (15-min call) |
| --- | --- | --- |
| **Scheduling & Time Zones** | Works smoothly across wide offsets (e.g., IST & GMT/EST); no late-night or early-morning calls. | Requires overlapping hours; gets tough when teams span 5+ hours. |
| **Documentation / Traceability** | Automatic searchable record of decisions, blockers, JSON keys, and links. | Spoken updates fade unless someone takes notes. |
| **Focus & Deep Work** | People post when switching tasks without interrupting coding flow. | Fixed time slot can break concentration mid-task. |
| **Speed on Complex Blockers** | Slower back-and-forth when a problem needs brainstorming (e.g., outage triage). | Fast real-time discussion, quick clarifications, and easier pairing. |
| **Engagement / Accountability** | Easy to skim or write vague "working on X" updates if unmoderated; someone can ignore a tag for hours. | Better energy, tone cues, and immediate team visibility. |
| **Best When Used** | Distributed teams across time zones, steady execution days, clear tickets, or days with few unknowns. | Co-located or overlapping teams, high-risk outages (`IMP-201` Day 4 triage), or early sprint kickoff. |

**Practical approach for this team:** Use **async stand-up** on normal days for smooth IST/GMT coordination, and spin up a short **targeted live huddle** during overlap hours only when a blocker actually needs real-time problem solving.

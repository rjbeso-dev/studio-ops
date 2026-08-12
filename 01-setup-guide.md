# Studio Ops — AI Project Kickoff for a Design Studio

A synthetic-persona operator system for a boutique hospitality design studio — the same rigour as Briarworks Operator OS, pointed at the exact domain from the Hunt St 024-886 assessment.

Workflow 1 (this build): **Project Kickoff** — when a deal is marked Won, turn the raw discovery-call notes into a structured project workspace and a drafted kickoff brief, with thin/vague notes flagged for human review instead of guessed at.

---

## The persona

**The design studio** — an eight-person boutique hospitality and retail design studio in Sydney. They design cafés, restaurants, wine bars, and retail fitouts across the eastern suburbs and inner west, led by a principal and a small team.

**The pain:** every time they win a project, kickoff is manual. Someone reads the discovery-call notes, sets up the project workspace, and writes a kickoff brief. It's slow, inconsistent, and the brief's quality depends entirely on who happened to write it — and on how good the discovery notes were.

**The system:** the moment a deal turns Won, Claude drafts the kickoff brief from the discovery notes, a Notion project workspace is created, and the brief lands there for the principal to review. Thin notes get flagged, not invented around.

---

## Notion schema — "Projects" database

Create a Notion database called **Projects** with these properties:

| Property | Type | Options / notes |
|---|---|---|
| Project Name | Title | e.g. "Fable Wine Bar — Surry Hills" |
| Client | Text | |
| Venue Type | Select | Café · Restaurant · Wine Bar · Retail · Other |
| Location | Text | Sydney suburb |
| Budget Band | Select | Under $150k · $150k–$400k · $400k–$1M · Over $1M |
| Status | Select | Kickoff · In Design · In Docs · On Site · Complete |
| Brief Quality | Select | Complete · Needs Review |
| Deal Won Date | Date | |

The drafted kickoff brief is written into the **page body** (as text blocks), so each project row opens into its own workspace with the brief ready to read.

---

## The kickoff brief Claude produces

Claude reads the discovery notes and returns structured JSON:

- **summary** — 2–3 sentence project summary
- **objectives** — what the client wants this venue to achieve
- **scope_highlights** — the key design/build scope points
- **timeline_notes** — any dates or sequencing mentioned
- **stakeholders** — named people and their roles
- **open_questions** — missing info the team must chase before design starts
- **brief_quality** — "Complete" if the notes were rich enough to draft confidently, or "Needs Review" if they were too thin/vague (in which case open_questions carries the gaps)

The **brief_quality** flag is the point: it's the working version of the Q4 assessment answer — *"the discovery notes may be too messy for good briefs; flag thin or missing notes to a human instead of guessing."* This system tests that assumption on every run.

---

## Build order

1. Create the Notion **Projects** database (above) and connect it to your Notion integration.
2. Build the 5-node workflow (see `03-workflow-build-guide.md`).
3. Run the synthetic deals (`02-synthetic-deals.json` via `04-test-runner.sh`) — one rich, one medium, one deliberately thin — and confirm the thin one flags "Needs Review."

## Stack

n8n · Claude Haiku 4.5 · Notion API · JavaScript · webhook trigger

# AI Project Kickoff Automation

An AI project-kickoff pipeline for a boutique hospitality design studio, built on **n8n + Claude + Notion** — the same defensive-design rigour as [Briarworks Operator OS](https://github.com/rjbeso-dev/operator-os), pointed at hospitality operations.

When a deal is marked **Won**, the system reads the raw discovery-call notes, drafts a structured kickoff brief, creates a Notion project workspace, and — crucially — **flags discovery notes that are too thin to brief confidently, routing them to a human instead of inventing details.**

**Live case study:** [rjbeso.com](https://rjbeso.com)

## Why it exists

Every won project starts with the same manual grind: read the discovery notes, set up the workspace, write a kickoff brief. It's slow, inconsistent, and the quality depends entirely on who does it — and on how good the notes were. This automates the grind while keeping a human in charge of anything the notes can't confidently support.

## The pipeline (5 nodes)

```
Deal Won Webhook → Normalize Fields → Claude Brief Drafter → Defensive Parser → Notion (project workspace)
```

1. **Deal Won Webhook** — receives the won-deal payload (project, client, venue type, budget, discovery notes)
2. **Normalize Fields** — flattens the payload to a stable schema (the contract every downstream node reads from)
3. **Claude Brief Drafter** — Haiku 4.5 turns the discovery notes into a structured brief (summary, objectives, scope, timeline, stakeholders, open questions) and judges `brief_quality`
4. **Defensive Parser** — strips code fences, validates, splits the brief to respect Notion's per-block limits, reaches back for the deal fields
5. **Notion — Create Project** — creates the project row and writes the full brief into the page body

## The key behaviour: it knows when *not* to draft

`brief_quality` is the point. Rich discovery notes produce a **Complete** brief. A thin 10-minute intro call produces **Needs Review** — with the missing information listed in `open_questions` instead of invented. The system does less when it knows less.

Tested against three synthetic deals of decreasing note quality; the sparse one correctly flags for human review on every run.

## Defensive design

| Layer | What it prevents |
|---|---|
| Markdown code-fence stripping | Claude wrapping JSON in ``` fences |
| Try/catch parse → safe degrade to "Needs Review" | A malformed response crashing the write |
| Confidence flag routes uncertain output to a human | The system inventing a brief from sparse notes |
| Select-option normalisation | An en-dash vs a hyphen silently breaking a Notion write |
| Notion block-limit handling (brief split + hard cap) | A long brief exceeding Notion's 2000-char paragraph limit |

## Repo contents

| File | What it is |
|---|---|
| `01-setup-guide.md` | Persona (a boutique design studio) + Notion schema |
| `02-synthetic-deals.json` | 3 test deals — rich, solid, and deliberately thin |
| `03-workflow-build-guide.md` | Node-by-node build guide |
| `04-test-runner.sh` | Posts the deals to the webhook in sequence |
| `workflows/` | Importable n8n export |

## Stack

n8n · Claude Haiku 4.5 · Notion API · JavaScript · webhook trigger

---

Built by [Ralph Javen Beso](https://rjbeso.com) · [github.com/rjbeso-dev](https://github.com/rjbeso-dev)

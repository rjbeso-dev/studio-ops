# Workflow build guide — Project Kickoff

Five nodes. Trigger → normalize → brain → defensive parse → action. Import `workflows/project-kickoff.json` or rebuild from this guide.

## 1. Deal Won Webhook
- **Webhook** node · Method POST · Path `deal-won`
- Respond: When Last Node Finishes → Response Data: First Entry JSON
- In production a CRM "deal stage = Won" webhook stands here; the test runner simulates it.

## 2. Normalize Fields
- **Edit Fields (Set)** · Manual Mapping · all String
- Maps `$json.body.*` → flat fields: `deal_id`, `project_name`, `client_name`, `venue_type`, `location`, `budget_band`, `discovery_notes`
- The contract layer: every later node reads these stable names, so the webhook shape can change without breaking anything downstream.

## 3. Claude Brief Drafter
- **HTTP Request** · POST `https://api.anthropic.com/v1/messages`
- Header Auth (Anthropic key) · header `anthropic-version: 2023-06-01`
- Body: `claude-haiku-4-5`, system prompt instructs a strict-JSON kickoff brief with a `brief_quality` judgement.
- **Prompt design note:** `brief_quality` reflects only whether the notes were detailed enough to start design — *not* whether every question is answered. Open questions are normal in a Complete brief. Only genuinely sparse notes get "Needs Review". (This distinction was tuned against real output — the first version over-flagged rich notes because it saw open questions.)

## 4. Defensive Parser
- **Code** node
- Strips markdown code fences; extracts the first `{...}`; `try/catch` parse degrading to "Needs Review" on failure.
- Validates `brief_quality` against `['Complete','Needs Review']`.
- Reaches back to `$('Normalize Fields').item.json` for the deal fields (input here is Claude's response).
- Builds the brief as two blocks (`brief_top` / `brief_bottom`), each `.slice(0, 1900)` — Notion caps a paragraph block at 2000 chars.

## 5. Notion — Create Project
- **Notion** node · Create Database Page · database `Projects`
- Title → `project_name`; properties → Client, Venue Type, Location, Budget Band, Status (`Kickoff`), Brief Quality, Deal Won Date
- Two paragraph blocks in the page body → `brief_top`, `brief_bottom`
- **Select-option gotcha:** Venue Type and Budget Band values must match the Notion options *exactly* — an en-dash vs a hyphen, or an accented vs plain "Cafe", silently fails the write. Keep the data and the options character-identical.

## Test
Publish, then `./04-test-runner.sh`. Expected: d01 & d02 → Complete, d03 (thin 10-min call) → Needs Review.

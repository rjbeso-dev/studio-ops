# Workflow export

Importable n8n definition for the Project Kickoff pipeline.

1. n8n → Workflows → Import from File → `project-kickoff.json`
2. Attach credentials: an Anthropic API key (HTTP Header Auth, header `x-api-key`) and a Notion integration token
3. Create the Notion **Projects** database per `../01-setup-guide.md` and point the Notion node at it
4. Publish, then run `../04-test-runner.sh`

Export contains credential references (names only) — no secrets.

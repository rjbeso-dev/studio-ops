#!/usr/bin/env bash
# Test runner for Vera Lane Studio — Project Kickoff
#
# POSTs each synthetic deal from 02-synthetic-deals.json to the n8n
# production webhook in sequence, with a 2-second delay between requests.
#
# Usage:
#   chmod +x 04-test-runner.sh
#   ./04-test-runner.sh

set -e

WEBHOOK_URL="${WEBHOOK_URL:-http://localhost:5678/webhook/deal-won}"
JSON_FILE="$(dirname "$0")/02-synthetic-deals.json"
SLEEP_SECONDS="${SLEEP_SECONDS:-2}"

if ! command -v jq >/dev/null 2>&1; then
  echo "jq is not installed. Install with: brew install jq"
  exit 1
fi

if [ ! -f "$JSON_FILE" ]; then
  echo "Cannot find $JSON_FILE"
  exit 1
fi

echo "Checking webhook at $WEBHOOK_URL..."
probe=$(curl -s -o /dev/null -w "%{http_code}" -X POST -H "Content-Type: application/json" \
  -d '{"deal_id":"_probe","project_name":"probe","client_name":"probe","venue_type":"Other","location":"probe","budget_band":"Under $150k","discovery_notes":"probe"}' \
  "$WEBHOOK_URL" || echo "000")
if [ "$probe" = "000" ]; then
  echo "Cannot reach $WEBHOOK_URL — is n8n running and the workflow published?"
  exit 1
fi
echo "Webhook reachable (HTTP $probe on probe)"
echo ""

total=$(jq '.deals | length' "$JSON_FILE")
index=0

echo "POSTing $total deals to $WEBHOOK_URL (${SLEEP_SECONDS}s between requests)"
echo "────────────────────────────────────────────────────────────"

jq -c '.deals[]' "$JSON_FILE" | while read -r deal; do
  index=$((index + 1))
  deal_id=$(echo "$deal" | jq -r '.deal_id')
  project=$(echo "$deal" | jq -r '.project_name' | cut -c1-40)
  expected=$(echo "$deal" | jq -r '.expected_brief_quality')

  printf "%d/%d  %-4s  [expect: %-12s]  %s\n" "$index" "$total" "$deal_id" "$expected" "$project"

  response=$(curl -s -o /dev/null -w "%{http_code}" \
    -X POST -H "Content-Type: application/json" -d "$deal" "$WEBHOOK_URL")

  if [ "$response" = "200" ]; then
    printf "       done 200 OK\n"
  else
    printf "       FAILED HTTP %s\n" "$response"
  fi

  if [ "$index" -lt "$total" ]; then
    sleep "$SLEEP_SECONDS"
  fi
done

echo "────────────────────────────────────────────────────────────"
echo ""
echo "Done. Check Notion -> Projects."
echo ""
echo "Expected result:"
echo "  d01  Fable Wine Bar     -> Brief Quality: Complete"
echo "  d02  Ovenbird Cafe      -> Brief Quality: Complete"
echo "  d03  New restaurant     -> Brief Quality: Needs Review  (thin 10-min call)"
echo ""
echo "The d03 flag is the point: the system refuses to invent a brief from"
echo "sparse notes and routes it to a human instead."

#!/usr/bin/env bash
# fetch-index.sh — Lightweight sessions index from Notion
# Outputs: date, theme, tags, summary snippet (no full page content)
# Token cost: ~30–60 tokens for a 10-session index

set -euo pipefail

if [ -z "${NOTION_API_KEY:-}" ] || [ -z "${NOTION_SESSIONS_DB:-}" ]; then
  echo "[notion-research] Not configured. Run setup first:"
  echo "  bash .claude/skills/notion-research/scripts/setup-notion.sh <parent-page-id>"
  exit 0
fi

RESPONSE=$(curl -s -X POST \
  "https://api.notion.com/v1/databases/${NOTION_SESSIONS_DB}/query" \
  -H "Authorization: Bearer ${NOTION_API_KEY}" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d '{
    "page_size": 10,
    "sorts": [{"property": "Date", "direction": "descending"}]
  }')

# Check for API error
if ! echo "$RESPONSE" | jq -e '.results' > /dev/null 2>&1; then
  echo "[notion-research] API error: $(echo "$RESPONSE" | jq -r '.message // "unknown error"')"
  exit 0
fi

COUNT=$(echo "$RESPONSE" | jq '.results | length')

if [ "$COUNT" -eq 0 ]; then
  echo "[notion-research] No sessions recorded yet. Database is empty."
  echo "Start a session and run /notion-research save to capture your first extraction."
  exit 0
fi

echo "($COUNT sessions)"
echo ""
echo "$RESPONSE" | jq -r '.results[] | (
  "- [" + (.properties.Date.date.start // "no-date") + "] " +
  "**" + (.properties.Theme.title[0].plain_text // "Untitled") + "**" +
  " | Tags: " + ([.properties.Tags.multi_select[].name] | join(", ") | if . == "" then "none" else . end) +
  " | " + (.properties.Summary.rich_text[0].plain_text // "" | .[0:100] | if . == "" then "(no summary)" else . end)
)'

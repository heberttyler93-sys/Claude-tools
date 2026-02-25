#!/usr/bin/env bash
# write-session.sh — Create a session record in Notion
#
# Required environment variables:
#   SESSION_THEME   — 3–6 word label for session focus
#   SESSION_SUMMARY — 2–3 sentence summary of what was explored and what shifted
#   SESSION_TAGS    — Comma-separated tags
#
# Example:
#   SESSION_THEME="Emergence and World Model Compression" \
#   SESSION_SUMMARY="Explored whether prediction and generation..." \
#   SESSION_TAGS="world-models,emergence,compression" \
#   bash .claude/skills/notion-research/scripts/write-session.sh

set -euo pipefail

: "${NOTION_API_KEY:?NOTION_API_KEY must be set}"
: "${NOTION_SESSIONS_DB:?NOTION_SESSIONS_DB must be set}"
: "${SESSION_THEME:?SESSION_THEME must be set}"
: "${SESSION_SUMMARY:?SESSION_SUMMARY must be set}"

TAGS="${SESSION_TAGS:-}"
DATE=$(date -u +%Y-%m-%d)

TAGS_JSON=$(echo "$TAGS" | tr ',' '\n' \
  | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' \
  | grep -v '^$' \
  | jq -R '{name: .}' \
  | jq -s '.')

PAYLOAD=$(jq -n \
  --arg db      "$NOTION_SESSIONS_DB" \
  --arg theme   "$SESSION_THEME" \
  --arg summary "$SESSION_SUMMARY" \
  --arg date    "$DATE" \
  --argjson tags "$TAGS_JSON" \
  '{
    "parent": {"database_id": $db},
    "properties": {
      "Theme":   {"title":     [{"type": "text", "text": {"content": $theme}}]},
      "Date":    {"date":      {"start": $date}},
      "Summary": {"rich_text": [{"type": "text", "text": {"content": $summary}}]},
      "Tags":    {"multi_select": $tags},
      "Status":  {"select":    {"name": "Active"}}
    }
  }')

RESPONSE=$(curl -s -X POST "https://api.notion.com/v1/pages" \
  -H "Authorization: Bearer ${NOTION_API_KEY}" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD")

if echo "$RESPONSE" | jq -e '.id' > /dev/null 2>&1; then
  SESSION_ID=$(echo "$RESPONSE" | jq -r '.id')
  echo "✓ Session recorded: \"${SESSION_THEME}\" on ${DATE} — id: ${SESSION_ID}"
else
  echo "✗ Failed to create session: $(echo "$RESPONSE" | jq -r '.message // "unknown error"')"
  exit 1
fi

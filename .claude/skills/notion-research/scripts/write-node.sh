#!/usr/bin/env bash
# write-node.sh — Create a knowledge node in Notion
#
# Required environment variables:
#   NODE_TYPE     — Tension | Framework | Frame Shift | Anomaly | Unresolved Edge | Self-Reference
#   NODE_TITLE    — Concise label for the node
#   NODE_CONTENT  — 1–3 sentence description
#   NODE_TAGS     — Comma-separated tags (e.g., "world-models,emergence")
#   NODE_SALIENCE — Integer 1–10 (default: 5)
#
# Example:
#   NODE_TYPE="Tension" \
#   NODE_TITLE="Prediction vs Generation" \
#   NODE_CONTENT="Two views on core AI computation..." \
#   NODE_TAGS="ai-architecture,world-models" \
#   NODE_SALIENCE=8 \
#   bash .claude/skills/notion-research/scripts/write-node.sh

set -euo pipefail

: "${NOTION_API_KEY:?NOTION_API_KEY must be set}"
: "${NOTION_NODES_DB:?NOTION_NODES_DB must be set}"
: "${NODE_TYPE:?NODE_TYPE must be set}"
: "${NODE_TITLE:?NODE_TITLE must be set}"
: "${NODE_CONTENT:?NODE_CONTENT must be set}"

TAGS="${NODE_TAGS:-}"
SALIENCE="${NODE_SALIENCE:-5}"
DATE=$(date -u +%Y-%m-%d)

# Build tags array — split on comma, trim whitespace, skip empty
TAGS_JSON=$(echo "$TAGS" | tr ',' '\n' \
  | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' \
  | grep -v '^$' \
  | jq -R '{name: .}' \
  | jq -s '.')

PAYLOAD=$(jq -n \
  --arg db     "$NOTION_NODES_DB" \
  --arg title  "$NODE_TITLE" \
  --arg type   "$NODE_TYPE" \
  --arg content "$NODE_CONTENT" \
  --argjson tags "$TAGS_JSON" \
  --argjson salience "$SALIENCE" \
  --arg date   "$DATE" \
  '{
    "parent": {"database_id": $db},
    "properties": {
      "Title":       {"title":     [{"type": "text", "text": {"content": $title}}]},
      "Type":        {"select":    {"name": $type}},
      "Content":     {"rich_text": [{"type": "text", "text": {"content": $content}}]},
      "Salience":    {"number":    $salience},
      "Status":      {"select":    {"name": "Open"}},
      "Tags":        {"multi_select": $tags},
      "Session Date":{"date":      {"start": $date}}
    }
  }')

RESPONSE=$(curl -s -X POST "https://api.notion.com/v1/pages" \
  -H "Authorization: Bearer ${NOTION_API_KEY}" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD")

if echo "$RESPONSE" | jq -e '.id' > /dev/null 2>&1; then
  NODE_ID=$(echo "$RESPONSE" | jq -r '.id')
  echo "✓ [${NODE_TYPE}] ${NODE_TITLE} (salience: ${SALIENCE}) — id: ${NODE_ID}"
else
  echo "✗ Failed to create node: $(echo "$RESPONSE" | jq -r '.message // "unknown error"')"
  exit 1
fi

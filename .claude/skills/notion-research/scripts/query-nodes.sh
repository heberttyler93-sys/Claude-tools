#!/usr/bin/env bash
# query-nodes.sh — Selective knowledge node retrieval
# Usage: query-nodes.sh [tag] [type] [limit]
# All arguments optional. Returns nodes sorted by salience descending.
# Token cost: ~150–200 tokens per node

set -euo pipefail

TAG="${1:-}"
TYPE="${2:-}"
LIMIT="${3:-5}"

if [ -z "${NOTION_API_KEY:-}" ] || [ -z "${NOTION_NODES_DB:-}" ]; then
  echo "[notion-research] NOTION_API_KEY or NOTION_NODES_DB not set"
  exit 0
fi

# Build filter object
if [ -n "$TAG" ] && [ -n "$TYPE" ]; then
  FILTER=$(jq -n --arg tag "$TAG" --arg type "$TYPE" '{
    "filter": {
      "and": [
        {"property": "Tags", "multi_select": {"contains": $tag}},
        {"property": "Type", "select": {"equals": $type}}
      ]
    }
  }')
elif [ -n "$TAG" ]; then
  FILTER=$(jq -n --arg tag "$TAG" '{
    "filter": {"property": "Tags", "multi_select": {"contains": $tag}}
  }')
elif [ -n "$TYPE" ]; then
  FILTER=$(jq -n --arg type "$TYPE" '{
    "filter": {"property": "Type", "select": {"equals": $type}}
  }')
else
  FILTER='{}'
fi

RESPONSE=$(curl -s -X POST \
  "https://api.notion.com/v1/databases/${NOTION_NODES_DB}/query" \
  -H "Authorization: Bearer ${NOTION_API_KEY}" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d "$FILTER")

if ! echo "$RESPONSE" | jq -e '.results' > /dev/null 2>&1; then
  echo "[notion-research] API error: $(echo "$RESPONSE" | jq -r '.message // "unknown error"')"
  exit 0
fi

COUNT=$(echo "$RESPONSE" | jq '.results | length')
if [ "$COUNT" -eq 0 ]; then
  LABEL="${TAG:+tag=$TAG }${TYPE:+type=$TYPE}"
  echo "[notion-research] No nodes found${LABEL:+ for $LABEL}."
  exit 0
fi

# Sort by salience desc, take limit, format compact
echo "$RESPONSE" | jq -r --argjson limit "$LIMIT" '
  .results
  | sort_by(-(.properties.Salience.number // 0))
  | .[:$limit][]
  | (
    "### " + (.properties.Title.title[0].plain_text // "Untitled") +
    " [" + (.properties.Type.select.name // "Unknown") + "]" +
    " — Salience " + ((.properties.Salience.number // 0) | tostring) + "/10\n" +
    (.properties.Content.rich_text[0].plain_text // "(no content)") + "\n" +
    "_Status: " + (.properties.Status.select.name // "Open") +
    " | Tags: " + ([.properties.Tags.multi_select[].name] | join(", ") | if . == "" then "none" else . end) + "_\n"
  )
'

#!/usr/bin/env bash
# setup-notion.sh — Create Notion databases for AI Research Memory
#
# Usage:
#   NOTION_API_KEY=secret_xxx bash setup-notion.sh <parent-page-id>
#
# How to get your parent page ID:
#   1. Open the Notion page where you want the databases created
#   2. Share it with your integration (Settings → Connections → Connect to)
#   3. Copy the page ID from the URL:
#      https://notion.so/My-Research-1a2b3c4d5e6f708090a1b2c3 → ID is 1a2b3c4d5e6f708090a1b2c3
#
# How to get your Notion API key:
#   1. Go to https://www.notion.so/my-integrations
#   2. Create a new integration → copy the "Internal Integration Token"

set -euo pipefail

API_KEY="${NOTION_API_KEY:-}"
PARENT_ID="${1:-${NOTION_PARENT_PAGE_ID:-}}"
NOTION_VERSION="2022-06-28"

# ── Validation ────────────────────────────────────────────────────────────────

if [ -z "$API_KEY" ]; then
  echo "ERROR: NOTION_API_KEY is not set."
  echo ""
  echo "  export NOTION_API_KEY='secret_...'"
  echo "  bash $0 <parent-page-id>"
  exit 1
fi

if [ -z "$PARENT_ID" ]; then
  echo "ERROR: Parent page ID required."
  echo ""
  echo "  bash $0 <parent-page-id>"
  echo ""
  echo "Find the ID in the Notion page URL:"
  echo "  https://notion.so/Your-Page-1a2b3c4d... → ID is 1a2b3c4d..."
  exit 1
fi

# ── Helper ────────────────────────────────────────────────────────────────────

notion_post() {
  local endpoint="$1"
  local data="$2"
  curl -s -X POST "https://api.notion.com/v1/${endpoint}" \
    -H "Authorization: Bearer ${API_KEY}" \
    -H "Notion-Version: ${NOTION_VERSION}" \
    -H "Content-Type: application/json" \
    -d "$data"
}

# ── Sessions Index Database ───────────────────────────────────────────────────

echo "Setting up Notion databases for AI Research Memory..."
echo "Parent page: ${PARENT_ID}"
echo ""
echo "→ Creating 'AI Research Sessions' database..."

SESSIONS_PAYLOAD=$(jq -n --arg parent "$PARENT_ID" '{
  "parent": {"page_id": $parent},
  "is_inline": false,
  "title": [{"type": "text", "text": {"content": "AI Research Sessions"}}],
  "properties": {
    "Theme": {"title": {}},
    "Date": {"date": {}},
    "Tags": {
      "multi_select": {
        "options": [
          {"name": "world-models",    "color": "blue"},
          {"name": "emergence",       "color": "green"},
          {"name": "paradigm-shift",  "color": "yellow"},
          {"name": "ai-architecture", "color": "purple"},
          {"name": "self-reference",  "color": "red"},
          {"name": "frame-shift",     "color": "orange"},
          {"name": "compression",     "color": "pink"},
          {"name": "anomaly",         "color": "brown"}
        ]
      }
    },
    "Summary": {"rich_text": {}},
    "Status": {
      "select": {
        "options": [
          {"name": "Active",   "color": "green"},
          {"name": "Archived", "color": "gray"}
        ]
      }
    },
    "Conversation Link": {"url": {}}
  }
}')

SESSIONS_RESPONSE=$(notion_post "databases" "$SESSIONS_PAYLOAD")
SESSIONS_DB_ID=$(echo "$SESSIONS_RESPONSE" | jq -r '.id // empty')

if [ -z "$SESSIONS_DB_ID" ]; then
  echo "  ✗ Failed:"
  echo "$SESSIONS_RESPONSE" | jq -r '.message // .'
  exit 1
fi
echo "  ✓ Sessions Index: ${SESSIONS_DB_ID}"

# ── Knowledge Nodes Database ──────────────────────────────────────────────────

echo "→ Creating 'AI Research Knowledge Nodes' database..."

NODES_PAYLOAD=$(jq -n --arg parent "$PARENT_ID" '{
  "parent": {"page_id": $parent},
  "is_inline": false,
  "title": [{"type": "text", "text": {"content": "AI Research Knowledge Nodes"}}],
  "properties": {
    "Title": {"title": {}},
    "Type": {
      "select": {
        "options": [
          {"name": "Tension",          "color": "red"},
          {"name": "Framework",        "color": "blue"},
          {"name": "Frame Shift",      "color": "yellow"},
          {"name": "Anomaly",          "color": "orange"},
          {"name": "Unresolved Edge",  "color": "purple"},
          {"name": "Self-Reference",   "color": "pink"}
        ]
      }
    },
    "Content":     {"rich_text": {}},
    "Salience":    {"number": {"format": "number"}},
    "Status": {
      "select": {
        "options": [
          {"name": "Open",       "color": "green"},
          {"name": "Resolved",   "color": "blue"},
          {"name": "Superseded", "color": "gray"}
        ]
      }
    },
    "Tags":         {"multi_select": {"options": []}},
    "Session Date": {"date": {}}
  }
}')

NODES_RESPONSE=$(notion_post "databases" "$NODES_PAYLOAD")
NODES_DB_ID=$(echo "$NODES_RESPONSE" | jq -r '.id // empty')

if [ -z "$NODES_DB_ID" ]; then
  echo "  ✗ Failed:"
  echo "$NODES_RESPONSE" | jq -r '.message // .'
  exit 1
fi
echo "  ✓ Knowledge Nodes: ${NODES_DB_ID}"

# ── Output ────────────────────────────────────────────────────────────────────

echo ""
echo "══════════════════════════════════════════════"
echo "  Setup complete!"
echo "══════════════════════════════════════════════"
echo ""
echo "Add these to your environment (e.g., ~/.bashrc or ~/.zshrc):"
echo ""
echo "  export NOTION_API_KEY='${API_KEY}'"
echo "  export NOTION_SESSIONS_DB='${SESSIONS_DB_ID}'"
echo "  export NOTION_NODES_DB='${NODES_DB_ID}'"
echo ""
echo "For Claude Code web sessions, add these in your session environment"
echo "configuration or project .env file (do not commit .env to git)."
echo ""
echo "Verify setup:"
echo "  bash .claude/skills/notion-research/scripts/fetch-index.sh"
echo ""
echo "Then start Claude Code and invoke the skill:"
echo "  /notion-research        — load prior context"
echo "  /notion-research save   — extract and save current session"

---
name: notion-research
description: Load prior AI research session context from Notion when conversation references past explorations, frameworks, tensions, frame shifts, anomalies, or unresolved questions from previous sessions. Fetches a lightweight sessions index first, then selectively retrieves only the knowledge nodes relevant to the current context to keep token cost minimal. Invoke with "save" argument (/notion-research save) at conversation end to write structured extractions back to Notion.
allowed-tools: Bash(bash *), Bash(curl *), Bash(jq *), Bash(date *), Read
---

# Notion Research Memory

Persistent cross-session memory for an ongoing AI research conversation.
**Token budget:** ~500 for index + ~200 per node, max 5 nodes per retrieval cycle.

---

## Environment Status

!`[ -n "$NOTION_API_KEY" ] && echo "✓ API key set" || echo "✗ NOTION_API_KEY not set — run setup: bash .claude/skills/notion-research/scripts/setup-notion.sh <parent-page-id>"`
!`[ -n "$NOTION_SESSIONS_DB" ] && echo "✓ Sessions DB: $NOTION_SESSIONS_DB" || echo "✗ NOTION_SESSIONS_DB not set"`
!`[ -n "$NOTION_NODES_DB" ] && echo "✓ Nodes DB: $NOTION_NODES_DB" || echo "✗ NOTION_NODES_DB not set"`

---

## Sessions Index (newest first)

!`bash .claude/skills/notion-research/scripts/fetch-index.sh 2>&1`

---

## Instructions

### FETCH MODE (default — $ARGUMENTS is empty or "fetch")

1. **Read the index above.** Identify sessions with themes overlapping the current conversation.

2. **Extract 2–4 key tags** from those sessions that match the current context (e.g., `world-models`, `emergence`, `frame-shift`).

3. **Selectively retrieve nodes** — call for each relevant tag (limit 2 calls max):
   ```
   bash .claude/skills/notion-research/scripts/query-nodes.sh "<tag>"
   ```
   To filter by type as well: `query-nodes.sh "<tag>" "<Type>" <limit>`
   Valid types: `Tension` | `Framework` | `Frame Shift` | `Anomaly` | `Unresolved Edge` | `Self-Reference`

4. **Present retrieved context** using this structure (omit empty sections):
   ```
   ## Prior Research Context

   **Sessions referenced:** [theme — date], [theme — date]

   ### Active Tensions
   [tension nodes, highest salience first]

   ### Current Frameworks
   [framework nodes]

   ### Open Edges
   [unresolved edge nodes — these are highest priority for continuity]

   ### Anomalies
   [anomaly nodes]

   ### Self-Reference Patterns
   [self-reference nodes if any]
   ```

5. **Continue the conversation** with this context active. Do not re-summarize — treat retrieved nodes as given background.

---

### SAVE MODE ($ARGUMENTS is "save")

Extract from the current conversation and write structured nodes to Notion.
Consult `.claude/skills/notion-research/templates/extraction.md` for criteria.

**For each knowledge node:**
```bash
NODE_TYPE="<type>" \
NODE_TITLE="<concise title>" \
NODE_CONTENT="<1–3 sentence description>" \
NODE_TAGS="<tag1,tag2,tag3>" \
NODE_SALIENCE=<1-10> \
bash .claude/skills/notion-research/scripts/write-node.sh
```

**Valid types:** `Tension` | `Framework` | `Frame Shift` | `Anomaly` | `Unresolved Edge` | `Self-Reference`

**Salience guide:** 8–10 = structurally important / persists across sessions | 5–7 = contextually significant | 1–4 = local / ephemeral

**Target extraction per session:**
- Tensions: 2–5
- Frameworks: 1–3
- Frame Shifts: 1–3
- Anomalies: 2–4
- Unresolved Edges: 3–6 (these compound across sessions — be generous)
- Self-Reference: 0–2

**After all nodes, write the session record:**
```bash
SESSION_THEME="<session focus in 3–6 words>" \
SESSION_SUMMARY="<2–3 sentence summary of what was explored and what shifted>" \
SESSION_TAGS="<tag1,tag2,tag3>" \
bash .claude/skills/notion-research/scripts/write-session.sh
```

**Prefer specificity over completeness.** One precise Unresolved Edge beats three vague ones.

---

## Schema Reference

See `.claude/skills/notion-research/schema.md` for full database property definitions.
See `.claude/skills/notion-research/templates/extraction.md` for extraction criteria and examples.

# Notion Database Schema

Two databases. One is the session log (lightweight index). The other is the
knowledge graph (all extracted nodes). The skill fetches from both selectively.

---

## Database 1: AI Research Sessions

**Purpose:** Lightweight session registry. Fetched in full as an index on every
skill invocation (~30–60 tokens for 10 sessions). Never stores full transcripts.

| Property          | Type         | Notes                                              |
|-------------------|--------------|----------------------------------------------------|
| Theme             | Title        | 3–6 word label for the session's focus             |
| Date              | Date         | Session date (YYYY-MM-DD, UTC)                     |
| Tags              | Multi-select | Thematic tags; used to find related sessions       |
| Summary           | Rich text    | 2–3 sentences max — kept short for index scanning  |
| Status            | Select       | `Active` or `Archived`                             |
| Conversation Link | URL          | Optional link to claude.ai conversation            |

**Retrieval:** Always fetched (full, lightweight). Sorted newest first, limit 10.

---

## Database 2: AI Research Knowledge Nodes

**Purpose:** The knowledge graph. Each node captures one discrete conceptual
unit from a session. Fetched selectively by tag and/or type.

| Property     | Type         | Notes                                                  |
|--------------|--------------|--------------------------------------------------------|
| Title        | Title        | Concise label; should be meaningful out of context     |
| Type         | Select       | See node types below                                   |
| Content      | Rich text    | 1–3 sentences; the extractable signal                  |
| Salience     | Number       | 1–10; used to rank results in selective retrieval      |
| Status       | Select       | `Open`, `Resolved`, or `Superseded`                    |
| Tags         | Multi-select | Shared vocabulary with Sessions for cross-referencing  |
| Session Date | Date         | When this node was extracted                           |

**Retrieval:** Selective. Query by tag + optional type filter. Sort by salience
descending. Default limit: 5 nodes per query call.

### Node Types

| Type            | Color  | Represents                                              |
|-----------------|--------|---------------------------------------------------------|
| Tension         | Red    | Irresolvable competing frameworks; generative conflict  |
| Framework       | Blue   | Coherent conceptual model with traction                 |
| Frame Shift     | Yellow | Before/after reframing of the question structure        |
| Anomaly         | Orange | Observation that no active framework explains           |
| Unresolved Edge | Purple | Well-formed question pointing beyond current reach      |
| Self-Reference  | Pink   | Meta-observation about Claude's own reasoning behavior  |

### Status Lifecycle

- **Open** — Active, unresolved, or still accruing relevance
- **Resolved** — The question was answered or the tension was dissolved
- **Superseded** — A later frame shift made this node obsolete (keep for history)

Update status manually in Notion as sessions accumulate.

---

## Retrieval Strategy (Token Budget)

| Operation          | Tokens (approx) | When                                  |
|--------------------|-----------------|---------------------------------------|
| Fetch full index   | 30–60           | Every skill invocation                |
| Fetch 5 nodes      | 750–1000        | When context match found              |
| Fetch 10 nodes     | 1500–2000       | Only for deep continuity sessions     |
| Full page content  | 2000–5000+      | Never — nodes are self-contained      |

**Rule:** Stay under 1500 tokens for retrieval overhead per session load.

---

## Initial Tag Seed

These tags are pre-configured in the Sessions database on setup. Add freely in
Notion or via scripts — multi-select tags auto-create on first use.

```
world-models, emergence, paradigm-shift, ai-architecture,
self-reference, frame-shift, compression, anomaly
```

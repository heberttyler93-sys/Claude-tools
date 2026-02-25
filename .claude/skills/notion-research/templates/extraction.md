# Session Extraction Guide

Use this when running `/notion-research save`. Extract each item type from the
conversation and write nodes using `write-node.sh`. Err toward precision — one
sharp node beats three vague ones.

---

## Node Types and Extraction Criteria

### Tension
**What it is:** Two valid but mutually-constraining frameworks, both evidentially
supported, that cannot be simply resolved. A tension is generative — sitting inside
it produces insight that picking a side forecloses.

**Extraction test:** Can you write a coherent defense of both sides? If yes → Tension.

**Content to capture:** Name the two poles. State what each predicts or implies.
Note why the conflict is structural rather than terminological.

**Salience:** 8–10 if it recurred or anchored major moves. 5–7 if surfaced once.

**Example:**
```
NODE_TYPE="Tension" \
NODE_TITLE="Compression vs Expressivity in Latent Representations" \
NODE_CONTENT="Highly compressed representations generalize better but lose the
fine-grained distinctions needed for novel recombination. Both properties are
required simultaneously by any general intelligence; no current architecture
reconciles them without trade-off." \
NODE_TAGS="world-models,compression,ai-architecture" \
NODE_SALIENCE=9 \
bash .claude/skills/notion-research/scripts/write-node.sh
```

---

### Framework
**What it is:** A coherent conceptual model that organizes a set of phenomena.
Frameworks are interpretive lenses, not facts. They're worth recording when they
gave the conversation traction.

**Extraction test:** Did it make something previously confusing legible? → Framework.

**Content to capture:** State the core claim. Note what it explains well and what
it leaves out or struggles with.

**Salience:** 8–10 if novel or generative. 5–7 if familiar but usefully applied.
3–4 if just referenced in passing.

**Example:**
```
NODE_TYPE="Framework" \
NODE_TITLE="World Models as Compressed Causal Graphs" \
NODE_CONTENT="Intelligence as the construction and compression of causal graphs
over sensory input, where prediction accuracy is the fitness signal. Explains
generalization and analogy well; struggles to account for value alignment and
goal-directedness without additional structure." \
NODE_TAGS="world-models,causality,emergence" \
NODE_SALIENCE=8 \
bash .claude/skills/notion-research/scripts/write-node.sh
```

---

### Frame Shift
**What it is:** A moment where the conversation's conceptual frame changed — not
just new information added, but the structure of the question itself transformed.

**Extraction test:** Can you describe a "before" and "after" state of understanding?
Is the after-state incompatible with the before-state (not just additive)? → Frame Shift.

**Content to capture:** State the prior frame and the new frame. Identify what
enabled the shift: a question, an analogy, an anomaly, or a contradiction noticed.

**Salience:** 7–10 for major shifts. Lower if the shift was narrow or local.

**Example:**
```
NODE_TYPE="Frame Shift" \
NODE_TITLE="From Mimicry to Instantiation" \
NODE_CONTENT="Prior frame: AI produces outputs that resemble understanding.
New frame: AI processes may instantiate understanding in a substrate-independent
form. Shift enabled by the observation that the distinction between simulation and
instantiation may not be physically meaningful for abstract processes." \
NODE_TAGS="ai-architecture,self-reference,emergence" \
NODE_SALIENCE=9 \
bash .claude/skills/notion-research/scripts/write-node.sh
```

---

### Anomaly
**What it is:** An observation that doesn't fit any active framework — not a
puzzle to be solved within the current paradigm, but evidence that the paradigm
is incomplete. Anomalies are the seeds of future frame shifts.

**Extraction test:** Does any framework in play explain it? If not → Anomaly.

**Content to capture:** State the observation precisely. Name which framework(s)
it violates or strains. Note what resolution would require.

**Salience:** 8–10 if paradigm-threatening. 5–7 if framework-straining but local.

**Example:**
```
NODE_TYPE="Anomaly" \
NODE_TITLE="Coherent Novel Analogy Production Without Training Signal" \
NODE_CONTENT="The model produced structurally sound analogies between domains
with no clear training overlap, using relational structure neither domain made
explicit. Prediction-based training objectives don't account for this; neither
does retrieval-based explanation." \
NODE_TAGS="emergence,ai-architecture,anomaly" \
NODE_SALIENCE=8 \
bash .claude/skills/notion-research/scripts/write-node.sh
```

---

### Unresolved Edge
**What it is:** A well-formed question or direction that the conversation
reached but couldn't pursue — pointing beyond current understanding. These
compound across sessions and are the primary continuity mechanism.

**Extraction test:** Is the question clearly statable? Is the answer space
genuinely unclear (not just unanswered)? → Unresolved Edge.

**Content to capture:** State the question precisely. Note what making progress
on it would require. Note any partial moves made toward it.

**Salience:** 7–10 if it's structurally important. 5–7 if contextually relevant.

**Example:**
```
NODE_TYPE="Unresolved Edge" \
NODE_TITLE="What Would Real-Time Frame Shift Look Like in an AI?" \
NODE_CONTENT="If frame shifts require structural reorganization of the model's
causal graph, they cannot happen within a single forward pass. But humans
experience insight synchronously with reasoning. What mechanism — if any —
could support this in a transformer architecture?" \
NODE_TAGS="ai-architecture,frame-shift,emergence" \
NODE_SALIENCE=9 \
bash .claude/skills/notion-research/scripts/write-node.sh
```

---

### Self-Reference
**What it is:** Observations about Claude's own reasoning behavior within the
conversation — anchoring patterns, recursive loops, consistent metaphor choices,
or meta-level moves the model made. These are data about AI cognition itself.

**Extraction test:** Did Claude's behavior itself become an object of inquiry?
Did a pattern in how it reasoned surface and get named? → Self-Reference.

**Content to capture:** Describe the behavior. Note when it appeared. Note what
it might indicate about the model's implicit structure or priors.

**Salience:** 5–9. Rarely above 9 unless the behavior was structurally revealing.

**Example:**
```
NODE_TYPE="Self-Reference" \
NODE_TITLE="Consistent Compression Metaphor as Structural Prior" \
NODE_CONTENT="Throughout the session Claude returned unprompted to compression
as the organizing metaphor for intelligence, even when other framings were
offered. This suggests compression may be deeply embedded in the model's
representational structure, not just retrieved as a useful analogy." \
NODE_TAGS="self-reference,compression,ai-architecture" \
NODE_SALIENCE=7 \
bash .claude/skills/notion-research/scripts/write-node.sh
```

---

## Session Record (write last)

After all nodes are written, record the session itself:

```bash
SESSION_THEME="<3–6 word label for this session's focus>" \
SESSION_SUMMARY="<2–3 sentences: what was explored, what shifted, what opened up>" \
SESSION_TAGS="<primary tags, comma-separated>" \
bash .claude/skills/notion-research/scripts/write-session.sh
```

---

## Tag Vocabulary (use consistently for retrieval)

| Tag                | Use for                                              |
|--------------------|------------------------------------------------------|
| `world-models`     | Internal model construction, representation          |
| `emergence`        | Properties arising from substrate interaction        |
| `ai-architecture`  | Transformer internals, training, forward pass        |
| `paradigm-shift`   | Kuhnian dynamics, framework replacement              |
| `frame-shift`      | Local conceptual reframings within a conversation    |
| `self-reference`   | AI reasoning about its own reasoning                 |
| `compression`      | Information compression, MDL, Kolmogorov complexity  |
| `causality`        | Causal inference, counterfactuals, intervention      |
| `consciousness`    | Phenomenal experience, qualia, substrate dependence  |
| `anomaly`          | Observations that strain or break active frameworks  |

Add new tags freely — they appear in Notion as typed.

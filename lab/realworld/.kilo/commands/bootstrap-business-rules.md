---
description: Extract business-rule candidates from a brownfield codebase as a confidence-ranked curation queue (BR-CAND-*). Static detection finds; the LLM only phrases. Does NOT produce the final catalog.
---

# Workflow: /bootstrap-business-rules

Extracts business-rule **candidates** from a brownfield codebase and delivers them as a
confidence-ranked queue, ready for human curation.

Does **not** produce the final catalog. Produces `BR-CAND-*` files with `status: candidate`.
A candidate becomes a curated rule only after `/validate-business-rules` and human sign-off.

## Principles (binding)

1. **Static finds, the LLM only phrases.** Detection is driven by structural signals in the
   code (conditionals, validations, guards, thresholds, state transitions). The LLM's job is
   to name and phrase what static analysis surfaced — not to invent rules from intuition.
2. **A candidate is not truth.** Every `BR-CAND-*` is a hypothesis awaiting curation.
3. **Every candidate traces to `file:line`.** No candidate ships without a code anchor.
4. **Recall over precision in detection; precision returns in curation.** It is cheaper to
   reject a false positive during curation than to miss a real rule. Over-detect here.

## Purpose

Business rules are the domain constraints embedded in code — often undocumented:
- Validation constraints ("an ExampleEntity over $10k requires manager approval")
- State transitions ("an ExampleEntity in state FULFILLED cannot transition back to PENDING")
- Thresholds and limits ("max 5 items per ExampleEntity")
- Eligibility and gating logic ("only premium-tier customers can access X")
- Calculation rules ("proration is computed as …")

These live scattered across services, validators, and conditionals. This workflow surfaces
them so they can be reviewed, named, and (later) formalized.

## When to run

- During brownfield bootstrap, after `/bootstrap-brownfield` (glossary + protected-areas exist)
- Per project or per module — scope the run to keep the candidate queue reviewable
- Before a large refactor of domain logic, to snapshot the rules currently encoded

## When NOT to run

- Before glossary exists — bounded-context clustering and naming degrade without it (optional but recommended)
- On a trivial module with no domain logic (pure DTO/mapping code)
- As a substitute for the curated catalog — this produces candidates, not the catalog

## Prerequisites

- Codebase accessible (source of truth for detection)
- Recommended: `docs/sdd/glossary.md` — improves `bounded_context` and clustering
- Recommended: `docs/sdd/protected-areas.md` — flags candidates that live inside a protected area

If glossary/protected-areas are missing, run `/bootstrap-brownfield` first (recommended) or
proceed with reduced clustering quality.

## Input

User provides:
- **Scope**: project path or module/package to scan (default: whole project `src/`)
- Optionally: **focus areas** (e.g., only validation logic, only state machines)

## Steps

### Step 1: Load context

Read (if present):
1. `docs/sdd/glossary.md` — canonical domain vocabulary for naming and clustering
2. `docs/sdd/protected-areas.md` — to flag candidates inside protected paths

Determine scan scope from user input. Do NOT proceed until scope is confirmed.

### Step 2: Static detection (finds the candidates)

Scan the scoped code for **structural signals** of encoded business logic. Detect, do not
yet phrase:

| Signal | What it looks like | Rule type hint |
|--------|--------------------|----------------|
| Guard conditionals | `if (exampleEntity.total > THRESHOLD) throw/deny/require…` | Constraint / gating |
| Validation annotations & checks | max/min/pattern/assert constraints, custom validators | Constraint |
| State transitions | `switch(status)`, enum transition maps, `canTransitionTo(...)` | State machine |
| Magic numbers / named constants | `MAX_ITEMS = 5`, `APPROVAL_LIMIT = 10_000` | Threshold |
| Eligibility checks | `if (customer.tier == PREMIUM)` gating a path | Eligibility |
| Calculations | proration, discount, tax, quota formulas | Calculation |
| Exception messages | thrown messages that state a rule ("cannot X while Y") | Constraint (high signal) |

For each hit, record: `file:line`, the code excerpt, the detected signal type, and any
constant/threshold value involved.

**Recall over precision**: capture borderline hits. Curation will prune.

### Step 3: Cluster and de-duplicate

Group raw hits into candidate rules:
- Merge hits that express the same rule across layers (validator + service + DB constraint)
- Assign a `bounded_context` using glossary terms when a hit references a domain concept
- Flag any hit whose `file:line` falls inside a `protected-areas.md` path

### Step 4: Phrase each candidate (the LLM's only job)

For each cluster, write a candidate rule statement in plain domain language, using **glossary
terms**. Keep it declarative and testable ("An X must/cannot/requires Y when Z"). Do NOT
generalize beyond what the code shows.

Assign a **confidence** based on signal strength:
- **high** — explicit exception message or dedicated validator stating the rule
- **medium** — clear guard conditional with a named constant
- **low** — magic number or ambiguous conditional; needs human confirmation

### Step 5: Emit candidate files

For each candidate, write `docs/sdd/business-rules/BR-CAND-{NNN}.md`:

```markdown
---
id: BR-CAND-{NNN}
status: candidate
confidence: high | medium | low
bounded_context: {glossary term or "unassigned"}
rule_type: constraint | state-transition | threshold | eligibility | calculation
in_protected_area: true | false
---

# BR-CAND-{NNN}: {short name}

## Statement (candidate)
{Declarative, testable rule phrased with glossary terms.}

## Evidence
- `src/.../ExampleValidator.ext:48` — `if (exampleEntity.total > APPROVAL_LIMIT) …`
- `src/.../ExampleService.ext:112` — enforcement path
- Constant: `APPROVAL_LIMIT = 10_000` (`ExampleConstants.ext:7`)

## Detected signal
Guard conditional + named constant + thrown exception message.

## Open questions for curation
- Is $10k the current policy value or a legacy default?
- Does this apply to all customer tiers?

## Protected area
{If in_protected_area: name the file + category, note curation needs the area's reviewer.}
```

### Step 6: Emit candidates report

Write `docs/sdd/business-rules/_candidates-report.md`:

```markdown
# Business Rule Candidates — Report

**Scope**: {module/path}
**Generated**: {ISO 8601 timestamp}
**Detector**: static signals + LLM phrasing

## Summary

| Metric | Value |
|--------|-------|
| Candidates found | {N} |
| High confidence | {n} |
| Medium confidence | {n} |
| Low confidence | {n} |
| Inside protected areas | {n} |
| Bounded contexts touched | {list} |

## Queue (ranked: high → low confidence)

| ID | Name | Type | Confidence | Context | Protected? |
|----|------|------|-----------|---------|-----------|
| BR-CAND-001 | ExampleEntity approval limit | threshold | high | ExampleEntity | no |
| BR-CAND-002 | ExampleEntity no re-open | state-transition | high | ExampleEntity | yes |
| … | | | | | |

## Curation next steps
1. Review high-confidence candidates first.
2. Run `/validate-business-rules` to check each candidate against code + protected areas.
3. Promote accepted candidates to the curated catalog (human decision).
4. Reject false positives; record the reason in the candidate file.
```

### Step 7: Surface checkpoint

```
═══════════════════════════════════════════════════════
BUSINESS RULE CANDIDATE EXTRACTION COMPLETE
═══════════════════════════════════════════════════════

Scope: {module/path}
Candidates: {N}  (high {n} / medium {n} / low {n})
Inside protected areas: {n}

Output:
  docs/sdd/business-rules/BR-CAND-*.md
  docs/sdd/business-rules/_candidates-report.md

These are CANDIDATES, not curated rules.
Next: /validate-business-rules, then human curation.
═══════════════════════════════════════════════════════
```

WAIT — do not treat candidates as a finished catalog.

## Rules

<rules>
  <rule severity="block">
    NEVER emit a candidate without a `file:line` anchor. Principle 3 is binding.
  </rule>
  <rule severity="block">
    NEVER mark a candidate as a curated/final rule. This workflow only produces status: candidate.
  </rule>
  <rule severity="block">
    NEVER invent a rule from domain intuition. If static detection did not surface a signal, do not phrase a candidate for it.
  </rule>
  <rule severity="warn">
    If a candidate falls inside a protected area, set in_protected_area: true and note the required reviewer — do not silently include it in normal curation.
  </rule>
  <rule severity="warn">
    If glossary is absent, state that clustering/naming quality is reduced rather than presenting contexts as authoritative.
  </rule>
</rules>

## Anti-patterns to avoid

- **Catalog masquerade**: presenting candidates as the final catalog. They are a queue.
- **Anchorless rules**: a rule statement with no `file:line`. Unverifiable, so worthless.
- **Precision-first detection**: filtering aggressively at detection time and missing real
  rules. Over-detect; prune in curation.
- **Intuition injection**: adding "rules that should exist" not present in the code.

## Companion

- `/validate-business-rules` — checks each `BR-CAND-*` against current code and protected
  areas, flags stale/contradicted candidates before human curation.

## Related

- `/bootstrap-brownfield` — produces glossary + protected-areas this workflow consumes
- `/bootstrap-glossary` — refresh vocabulary used for clustering/naming
- `docs/sdd/business-rules/` — output directory (candidates queue)

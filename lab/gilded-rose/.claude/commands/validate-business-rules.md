---
description: Validate business-rule candidates (BR-CAND-*) against current code and protected areas before human curation. Flags stale, contradicted, or unanchored candidates. Companion to bootstrap-business-rules.
---

# Workflow: /validate-business-rules

Companion to `/bootstrap-business-rules`. Validates each `BR-CAND-*` candidate against the
**current** codebase and protected areas, so human curation reviews a clean, trustworthy
queue rather than raw extractor output.

Does not promote candidates to the catalog — promotion is a human decision. This workflow
grades candidates and surfaces problems.

## Principles (binding)

1. **Re-verify against live code.** A candidate is only as good as its anchor. If the
   `file:line` moved or the logic changed, the candidate is stale.
2. **Contradiction is a finding, not a silent drop.** If two candidates state opposing
   rules, surface both — do not pick one.
3. **Protected-area candidates need the right reviewer.** Flag them; do not wave them through.

## When to run

- After `/bootstrap-business-rules` produced a candidate queue
- Before human curation of `docs/sdd/business-rules/`
- Re-run after code changes to detect newly-stale candidates

## When NOT to run

- No `BR-CAND-*` files exist yet — run `/bootstrap-business-rules` first
- On already-curated catalog rules (this validates candidates, not the final catalog)

## Prerequisites

- `docs/sdd/business-rules/BR-CAND-*.md` exist
- Codebase accessible (to re-verify anchors)
- Recommended: `docs/sdd/protected-areas.md`, `docs/sdd/glossary.md`

## Input

- Optionally: specific `BR-CAND-*` IDs to validate (default: all in `business-rules/`)

## Steps

### Step 1: Load candidates and context

Read all `BR-CAND-*.md` in `docs/sdd/business-rules/`, plus `protected-areas.md` and
`glossary.md` if present.

### Step 2: Re-verify each anchor

For each candidate, open the referenced `file:line`:

| Check | Pass | Fail → verdict |
|-------|------|----------------|
| Anchor exists | line present, in bounds | STALE-ANCHOR |
| Logic still present | the conditional/validator/constant still encodes the rule | CONTRADICTED-BY-CODE |
| Constant value matches | e.g., `APPROVAL_LIMIT` still `10_000` | VALUE-DRIFT |
| Statement matches code | phrasing reflects what the code actually does | MIS-PHRASED |

Record the verdict per candidate: **CONFIRMED**, **STALE-ANCHOR**, **CONTRADICTED-BY-CODE**,
**VALUE-DRIFT**, or **MIS-PHRASED**.

### Step 3: Cross-check candidates against each other

- Detect **duplicates** (same rule, different IDs) → recommend merge
- Detect **contradictions** (opposing statements) → flag both, surface to curation
- Detect **glossary drift** (candidate uses a non-canonical term) → suggest canonical term

### Step 4: Protected-area gating

For each candidate with `in_protected_area: true`, confirm it names the protected file,
its category, and the required reviewer (per `protected-areas.md`). If missing, add it.

### Step 5: Grade the queue

Assign a curation-readiness grade per candidate:
- **READY** — CONFIRMED, anchored, canonical terms, reviewer identified if protected
- **NEEDS-FIX** — MIS-PHRASED / VALUE-DRIFT / glossary drift (fixable without re-extraction)
- **REJECT-SUGGESTED** — STALE-ANCHOR / CONTRADICTED-BY-CODE (candidate no longer reflects code)

Do NOT auto-delete candidates. Grading is advisory; humans curate.

### Step 6: Emit validation report

Write `docs/sdd/business-rules/_validation-report.md`:

```markdown
# Business Rule Candidates — Validation Report

**Validated**: {ISO 8601 timestamp}
**Candidates validated**: {N}

## Summary

| Grade | Count |
|-------|-------|
| READY | {n} |
| NEEDS-FIX | {n} |
| REJECT-SUGGESTED | {n} |

## Findings

| ID | Verdict | Grade | Note |
|----|---------|-------|------|
| BR-CAND-001 | CONFIRMED | READY | — |
| BR-CAND-002 | VALUE-DRIFT | NEEDS-FIX | APPROVAL_LIMIT 10_000 → 15_000 in code |
| BR-CAND-003 | STALE-ANCHOR | REJECT-SUGGESTED | ExampleValidator.ext:48 no longer exists |

## Contradictions
{Pairs of candidates that disagree — both surfaced, none dropped.}

## Duplicates
{Candidate IDs recommended for merge.}

## Protected-area candidates
{Candidates needing a specific reviewer before curation.}

## Next steps
1. Fix NEEDS-FIX candidates (re-phrase / update value).
2. Review REJECT-SUGGESTED — confirm the rule truly disappeared before deleting.
3. Resolve contradictions with the domain owner.
4. Promote READY candidates to the curated catalog (human decision).
```

### Step 7: Surface checkpoint

```
═══════════════════════════════════════════════════════
BUSINESS RULE VALIDATION COMPLETE
═══════════════════════════════════════════════════════

Candidates validated: {N}
READY {n} / NEEDS-FIX {n} / REJECT-SUGGESTED {n}
Contradictions: {n}   Duplicates: {n}   Protected: {n}

Report: docs/sdd/business-rules/_validation-report.md

Grading is advisory. Humans curate; nothing was deleted.
═══════════════════════════════════════════════════════
```

## Rules

<rules>
  <rule severity="block">
    NEVER auto-delete or auto-promote a candidate. This workflow grades; humans decide.
  </rule>
  <rule severity="block">
    NEVER drop one side of a contradiction silently. Surface both (Principle 2).
  </rule>
  <rule severity="warn">
    If a candidate's anchor no longer resolves, mark STALE-ANCHOR — do not re-derive a new anchor to keep it alive.
  </rule>
  <rule severity="warn">
    If a protected-area candidate lacks a named reviewer, add it before marking READY.
  </rule>
</rules>

## Related

- `/bootstrap-business-rules` — produces the `BR-CAND-*` queue this validates
- `/validate-artifact-staleness` — analogous drift check for the base SDD artifacts
- `docs/sdd/business-rules/` — candidates + reports directory

---
description: Select canonical examples from existing code for each pattern in pattern-catalog.md. Produces docs/sdd/examples/ with annotated extracts. Does NOT generate new code.
auto_execution_mode: 1
---

# Workflow: /bootstrap-select-examples

Curate canonical code examples from existing codebase, one per documented pattern. Output is `docs/sdd/examples/` — annotated extracts AI agents and contributors reference when implementing new code in that pattern.

Does NOT generate new code. Selects, extracts, annotates code that already exists. For patterns lacking adequate examples, run `/bootstrap-generate-examples` afterward.

## Why select examples (not just the catalog)

`pattern-catalog.md` describes patterns in prose with path:line references. Works for human reviewers but provides poor grounding for AI agents — line references are noise without context, prose definition leaves room for interpretation.

A curated example file extracts actual code, places it next to pattern definition, adds annotations explaining *why* this is canonical. Produces grounding strong enough for an AI agent to apply pattern by analogy without re-deriving from prose.

## When to run

- After `/bootstrap-brownfield`
- After `pattern-catalog.md` reviewed and ACCEPTED
- When updating examples after major catalog refresh
- When examples are stale (referenced files moved, deprecated, significantly changed)

## When NOT to run

- Before pattern catalog produced and accepted
- For patterns marked DRAFT in catalog
- When codebase too volatile (examples will go stale immediately)

## Pre-flight

Verify:
- `docs/sdd/pattern-catalog.md` exists and ACCEPTED
- `docs/sdd/glossary.md` exists
- `docs/sdd/protected-areas.md` exists
- Codebase root identified
- Recent commit SHA captured

If `docs/sdd/examples/` already has content:
- **CHECKPOINT**: show what would be replaced
- Offer per-category replacement
- WAIT for confirmation per category

## Workflow

### Step 1: Enumerate patterns

Read `pattern-catalog.md`. For each canonized pattern, capture:
- Pattern name and category
- Canonical example (path:line)
- Contrasting examples (path:line × 2)
- Anti-pattern reference (path:line, if present)

Build working list: `{ pattern → candidates[] }`. Patterns with zero candidates start as gaps and skip to Step 5.

### Step 2: Score candidates per pattern

For each candidate, compute 0.0-1.0 score:

| Criterion | Weight | What good looks like |
|---|---|---|
| Clarity | 30% | Readable; meaningful names; minimal noise |
| Self-contained | 25% | Few dependencies on outer context |
| Stable | 20% | Not in deprecated module; no `@Deprecated`; recent commits don't churn |
| Pattern alignment | 15% | Matches catalog definition exactly (no drift) |
| Length appropriate | 10% | 15-60 lines |

**Disqualifiers** — candidate excluded regardless of score:
- File in `protected-areas.md` with FORBIDDEN policy on read-extract
- File in deprecated module flagged in `tech-stack.md`
- Contains hardcoded secrets, real PII, real-looking sensitive data
- Pattern alignment below 80%
- Not touched in > 24 months AND no test exercises it (likely dead code)

### Step 3: Select per pattern

For each pattern, select:
- **1 primary example** — highest-scoring qualified candidate, OR catalog's canonical_example if scored ≥ 0.7
- **0-1 contrasting** — only if clearly distinct legitimate variant exists AND score ≥ 0.6
- **0-1 anti-pattern** — only if catalog references one AND it has educational value

**If no candidate ≥ 0.7**:
- Mark as GAP for gaps report
- Do NOT force-select poor example. Bad example worse than no example.

### Step 4: Extract and annotate

For each selected example, produce markdown file at:

```
docs/sdd/examples/{category-kebab}/{pattern-kebab-name}.md
```

Following structure:

```markdown
# Example: {Pattern Name}

**Category**: {one of 6}
**Pattern reference**: docs/sdd/pattern-catalog.md#{pattern-anchor}
**Source**: `{relative/path/to/file.ext}:{line-start}-{line-end}`
**Source commit**: `{git SHA short}`
**Selected on**: {ISO 8601 date}
**Selection score**: {0.00 - 1.00}
**Confidence**: {high | medium | low}

## What this example demonstrates

{1-2 sentences. Tie back to pattern definition. State single most important takeaway.}

## Code

(language-tagged code block, exact excerpt, 15-60 lines)

## What to notice

- {Annotation 1: specific construct and why it matters}
- {Annotation 2: structural choice and rationale}
- {Annotation 3: how this aligns with pattern definition}

## What to avoid

- {Common mistake 1 when applying this pattern}
- {Common mistake 2}

## Glossary terms used

- [{Canonical Term 1}] — {1-line note about its role here}
- [{Canonical Term 2}] — {1-line note}

## Related examples

- {Cross-reference; otherwise omit section}

## Provenance

- Selected by: /bootstrap-select-examples
- Selection score: {0.00 - 1.00}
- Catalog version: pattern-catalog.md (commit {SHA})
- Glossary version: glossary.md (commit {SHA})
- Reviewed by: pending  ← marks change to name on review acceptance
```

### Step 5: Identify gaps

After all patterns processed, produce `docs/sdd/examples/_gaps.md`:

```markdown
# Examples Gaps Report

Generated: {ISO 8601}
Pattern catalog: pattern-catalog.md (commit {SHA})
Total patterns: {N}
Patterns with examples: {P}
Patterns flagged as gaps: {G}

## Patterns without adequate examples

### {Pattern Name}

- **Category**: {one of 6}
- **Highest candidate score**: {0.00 - 0.69}
- **Reason**: {no candidate met threshold | all in protected areas | all deprecated | all exceed length cap}
- **Best candidate path** (rejected, for reference): `{path}:{line}` — score {0.xx}
- **Recommended action**:
  - [ ] Generate reference via /bootstrap-generate-examples (if eligible)
  - [ ] Refactor codebase to provide real example
  - [ ] Accept gap as known limitation
  - [ ] Re-evaluate pattern catalog (over-specified?)
```

### Step 6: Self-validate

Before finalizing, verify:
- Every pattern from catalog has either example file OR entry in `_gaps.md`
- Every example file has all required front-matter fields
- All `path:line` references verified to exist in captured commit SHA
- No example file contains data marked sensitive in `protected-areas.md`
- All glossary terms in annotations exist in glossary
- Cross-references resolve
- All code blocks length-appropriate (15-60 lines)
- No example pulls from disqualified file

If any check fails: fix and re-run. Do NOT commit partial selection.

### Step 7: Surface checkpoint

After self-validation passes:

```
Examples written to docs/sdd/examples/
Examples selected and annotated: {E}
Patterns with examples: {P} of {N} ({%}%)
Patterns flagged as gaps: {G}

Coverage by category:
  Architectural:                    {p}/{n}
  Persistence:                      {p}/{n}
  API Contracts:                    {p}/{n}
  Cross-cutting:                    {p}/{n}
  Security/Audit/Data-Integrity:    {p}/{n}
  Domain-specific:                  {p}/{n}

Recommended next:
  - Review docs/sdd/examples/_gaps.md
  - Run /bootstrap-generate-examples for ELIGIBLE gaps
  - OR proceed to feature specs using available examples
```

WAIT for review acceptance before treating examples as authoritative.

## Rules

<rules>
  <rule severity="block">
    NEVER select example from file in protected-areas.md without verifying action policy permits read-extract.
  </rule>
  <rule severity="block">
    NEVER fabricate source line range. Every example must point to real code in known commit SHA.
  </rule>
  <rule severity="block">
    NEVER force-select poor example to fill gap. Empty space more useful than misleading content.
  </rule>
  <rule severity="block">
    NEVER edit extracted code in example file. Show what is in source.
  </rule>
  <rule severity="warn">
    If > 30% of patterns are gaps, catalog may be aspirational. Recommend reviewing pattern-catalog.md for over-reach.
  </rule>
  <rule severity="warn">
    Examples from files older than 12 months should be flagged for re-review during acceptance.
  </rule>
  <rule severity="warn">
    If selection score for primary example in 0.7-0.8 range, surface this in front-matter so reviewers know to scrutinize.
  </rule>
</rules>

[REVIEW-1: 0.7 acceptable threshold and 0.6 contrasting threshold are heuristic. Calibrate after first run.]

[REVIEW-2: "Best candidate path" in _gaps.md included even for rejected candidates. Reviewers can decide whether to refactor that file (often cheapest path).]

[REVIEW-3: Expect a higher gap rate in the Domain-specific category if legacy code interleaves core `{domain}` logic with API/persistence concerns. Fix is usually refactoring, not generating references.]

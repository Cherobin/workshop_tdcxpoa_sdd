---
description: Full brownfield bootstrap. Runs analyze-codebase-patterns, extract-domain-terms, detect-protected-areas in sequence, cross-validates, produces consolidated bootstrap-report.md.
auto_execution_mode: 1
---

# Workflow: /bootstrap-brownfield

Produce all three brownfield SDD artifacts (`pattern-catalog.md`, `glossary.md`, `protected-areas.md`) plus consolidated `bootstrap-report.md` summarizing findings, gaps, cross-artifact inconsistencies, and recommended next steps.

Heaviest bootstrap workflow. Allocate sufficient time and review attention.

## When to run

- First-time SDD adoption on existing codebase
- Major refactor or domain expansion that obsoletes previous artifacts
- Compliance audit prep (snapshot of patterns + vocabulary + protections)
- After significant codebase growth (e.g., +30% files since last run)

## When NOT to run

- Greenfield project → use `/bootstrap-constitution` and write artifacts manually
- Recent run exists and codebase has not changed materially → re-running wastes review attention
- Constitution does not exist → run `/bootstrap-constitution` first
- Codebase > 5000 files → run per-module, not whole-repo

## Pre-flight (mandatory)

Verify:
- All three skills exist:
  - `skills/analyze-codebase-patterns/SKILL.md`
  - `skills/extract-domain-terms/SKILL.md`
  - `skills/detect-protected-areas/SKILL.md`
- `docs/sdd/` exists
- `docs/sdd/constitution.md` exists (read for context: domain hint, compliance profile)
- Codebase root identified
- Recent commit SHA captured (traceability across all three artifacts)
- Sufficient compute and time budget for all three skills + cross-validation + consolidation

For each artifact that already exists, surface CHECKPOINT individually:
- Show what would be replaced
- WAIT for confirmation per file (granular, not all-or-nothing)
- Default if dismissed: skip corresponding skill, continue with others

## Workflow

### Step 1: Run analyze-codebase-patterns

Inputs:
- `codebase_root`: project root
- `entry_modules`: from constitution (or all)
- `domain_scope`: auto-detect
- `output_path`: `docs/sdd/pattern-catalog.md`
- `exclude_globs`: project default

Invoke skill. Wait for completion. **Verify "Self-validation: PASSED".**

If validation fails: STOP. Do not proceed to step 2. Downstream skills depend on stable pattern catalog.

Capture skill metadata (timing, signals matched, warnings) for consolidated report.

### Step 2: Run extract-domain-terms

Inputs:
- `codebase_root`: same
- `domain_hint`: from constitution
- `seed_terms`: from constitution non-negotiables naming domain concepts
- `output_path`: `docs/sdd/glossary.md`

Invoke. Wait for completion. Verify pass.

**Coverage check** (if the constitution names core domain concepts via `domain_hint`): verify those core terms are present. If any missing, capture as critical warning for consolidated report.

### Step 3: Run detect-protected-areas

Inputs:
- `codebase_root`: same
- `compliance_profile`: from constitution (default `{compliance-profile}`)
- `mode`: `recall` for first run
- `output_path`: `docs/sdd/protected-areas.md`

Invoke. Wait for completion. Verify pass.

If `mode = recall` flags > 30% of files, capture as warning.

### Step 4: Cross-validate outputs

After all three skills succeed, run consistency checks across artifacts.

**Glossary ↔ pattern catalog**:
- Pattern names should use canonical glossary terms
- Flag any pattern referencing term not in glossary OR non-canonical alias

**Glossary ↔ protected areas**:
- Protected-area entries should reference canonical terms
- Flag any description using non-canonical synonym

**Pattern catalog ↔ protected areas**:
- Patterns in Security/Audit/Data-Integrity (98% threshold) should map to protected areas
- Flag any 98%-threshold pattern with no corresponding protected-area entry
- Flag any protected-area entry with no corresponding canonized pattern

**Cross-validation produces inconsistencies list for consolidated report.** NOT blocking — surfaced for human resolution.

### Step 5: Produce consolidated bootstrap-report.md

Write `docs/sdd/bootstrap-report.md`:

```markdown
# SDD Brownfield Bootstrap Report

Generated: {ISO 8601 timestamp}
Codebase commit: {git SHA short}
Workflow: bootstrap-brownfield
Constitution version: {date or git ref}

## Artifacts produced

| Artifact | Path | Status | Counts |
|---|---|---|---|
| Pattern catalog | docs/sdd/pattern-catalog.md | {PASSED} | {N patterns / 6 cats / I inconsistencies} |
| Glossary | docs/sdd/glossary.md | {PASSED} | {T terms / C cats / F flagged} |
| Protected areas | docs/sdd/protected-areas.md | {PASSED} | {A areas / 6 cats / L low-conf} |

## Summary findings

{2-3 paragraph prose summary. Lead with most important.}

## Critical warnings

{Explicit list of warnings raised by individual skills.}

## Cross-validation results

### Glossary ↔ pattern catalog
{List of inconsistencies. Empty if none.}

### Glossary ↔ protected areas
{List. Empty if none.}

### Pattern catalog ↔ protected areas
{List. Empty if none.}

## Coverage gaps

{Categories with zero or low coverage across three artifacts.}

## Recommended next steps

1. Review flagged terms in glossary.md ({F} flagged)
2. Review critical inconsistencies in pattern-catalog.md ({C} flagged)
3. Review low-confidence areas in protected-areas.md ({L} low-confidence)
4. Resolve cross-validation inconsistencies ({X} found)
5. Run /bootstrap-select-examples to pick canonical examples
6. Run /bootstrap-generate-examples to fill thin areas
7. Begin first feature spec using these artifacts as authoritative reference

## Skill execution metadata

| Skill | Wall time | Files analyzed | Warnings emitted |
|---|---|---|---|
| analyze-codebase-patterns | {seconds} | {N} | {count} |
| extract-domain-terms | {seconds} | {N} | {count} |
| detect-protected-areas | {seconds} | {N} | {count} |

## Acceptance criteria

This bootstrap is ACCEPTED when:
- [ ] All three skills passed self-validation
- [ ] Cross-validation inconsistencies resolved or explicitly accepted
- [ ] Coverage check for the constitution's core domain terms PASSED
- [ ] Critical warnings (if any) addressed
- [ ] Bootstrap report reviewed by tech lead and compliance representative

Until all checkboxes checked, treat artifacts as DRAFT — downstream specs may use them but should be re-validated after bootstrap fully accepted.
```

### Step 6: Surface checkpoint

After report written:

```
Brownfield bootstrap COMPLETE. Artifacts written to docs/sdd/.

  ✓ docs/sdd/pattern-catalog.md
  ✓ docs/sdd/glossary.md
  ✓ docs/sdd/protected-areas.md
  ✓ docs/sdd/bootstrap-report.md

Critical warnings: {N}
Cross-validation inconsistencies: {X}
Status: DRAFT until acceptance criteria met (see bootstrap-report.md)

Recommended next: review bootstrap-report.md before proceeding to feature specs.
```

WAIT for acceptance before considering bootstrap complete.

## Rules

<rules>
  <rule severity="block">
    NEVER continue past failed skill. Skills depend on each other for cross-validation context.
  </rule>
  <rule severity="block">
    NEVER skip cross-validation. Catches inconsistencies no single skill sees.
  </rule>
  <rule severity="block">
    NEVER mark bootstrap as ACCEPTED automatically. Acceptance is human decision against criteria in bootstrap-report.md.
  </rule>
  <rule severity="warn">
    If codebase > 5000 files, recommend per-module instead of whole-repo. Single-shot produces signal-poor outputs and review fatigue.
  </rule>
  <rule severity="warn">
    If recall mode flags > 30% of files in detect-protected-areas, recommend reviewing signal calibration before accepting.
  </rule>
  <rule severity="warn">
    If cross-validation surfaces > 30 inconsistencies, artifacts under-aligned. Pause and resolve before accepting.
  </rule>
</rules>

[REVIEW-5: Cross-validation rules are heuristic. Calibrate during first run on the actual `{project}` codebase.]

[REVIEW-6: Step 5 (consolidated report) opinionated about "DRAFT until acceptance". For lower-stakes projects, may relax. For a strict `{compliance-profile}`, gate appropriate.]

[REVIEW-7: Per-module execution (recommended for > 5000 files) not currently implemented. Add `--module` parameter and iteration logic in future revision if needed.]

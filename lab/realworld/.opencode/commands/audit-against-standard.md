---
description: Audit a target project against the central reference standard (reference/), produce a ranked deviation report, and generate a conformance spec → plan → tasks for the actionable gaps. Stops before implementation — human approves, then /roadmap-implement runs.
---

# Workflow: /audit-against-standard

Reads the central **reference standard** (`reference/`), scans a **target project**,
finds where the project deviates from the standard, ranks the deviations, and generates a
**conformance spec → plan → tasks** to close the gaps.

This is the *pasta padrão → lê o padrão → passa no projeto → acha os problemas → gera o
ajuste seguindo o padrão* flow. It **stops before implementation**: a human approves the
conformance plan, then `/roadmap-implement` executes it.

## When to run

- Bringing a project up to the org/workspace standard
- Periodic drift check ("is project X still conformant?")
- Onboarding a project into the SDD framework
- Before a cross-project migration, to size the gap

## When NOT to run

- No reference standard exists → run `/build-reference-standard` first
- The change you want is project-local and not about conformance → use the normal roadmap pipeline
- The reference standard itself is known-stale → refresh it first (don't conform to a bad standard)

## Prerequisites

- `reference/` populated (constitution, glossary, pattern-catalog, protected-areas, coding-conventions)
- Target project accessible (its code; ideally also a bootstrapped `docs/sdd/`)

## Input

- **target**: path to the project to audit
- **reference**: default `reference/`
- **dimensions** (optional): subset to audit — default all five
- **conformance** (optional): `report-only` or `report+generate` — default **report+generate** (stop before implement)

## Steps

### Step 1: Load the standard and the target

Read:
1. `reference/constitution.md`, `reference/glossary.md`, `reference/pattern-catalog.md`,
   `reference/protected-areas.md`, `reference/coding-conventions.md`
2. Target project's `docs/sdd/` if present (to compare standard-to-standard)
3. Target project's code (source of truth for actual behavior)

If the target has no `docs/sdd/`, note that the audit runs code-only (lower precision on
intent) and recommend `/bootstrap-brownfield` for a richer audit.

Do NOT proceed until the reference standard is fully loaded.

### Step 2: Dimension-by-dimension comparison

For each dimension, compare the target against the reference and record deviations. Every
deviation must cite `file:line` (or artifact location) and the **reference rule it violates**.

| Dimension | What a deviation looks like |
|-----------|-----------------------------|
| **Patterns** | Target implements something the reference has a canonical pattern for, but diverges; or is missing a required pattern |
| **Glossary** | Target uses a non-canonical term / a deprecated synonym; or a domain concept with no canonical name |
| **Conventions** | Error handling / logging / security / structure differs from the reference convention |
| **Protected areas** | Sensitive code in the target is not protected per the reference's categories/policies |
| **Constitution** | Target violates a reference non-negotiable |

For each deviation capture: dimension, target `file:line`, the reference rule, the delta
(what it is vs what the standard wants), and a proposed fix direction.

### Step 3: Rank deviations by severity

| Severity | Criteria |
|----------|----------|
| **BLOCKER** | Violates a constitution non-negotiable, or an unprotected security/compliance-sensitive path |
| **HIGH** | Diverges from a canonical Security / Audit / Data-Integrity pattern (the high-threshold ones) |
| **MEDIUM** | Diverges from a standard non-critical pattern or convention |
| **LOW** | Vocabulary drift, cosmetic/structural convention gaps |

### Step 4: Emit the deviation report

Write the deviation report to EXACTLY this path: `docs/sdd/audit/conformance-report.md` in the target project (create the `docs/sdd/audit/` folder if it does not exist):

```markdown
# Standard Conformance Audit — {project}

**Audited**: {ISO 8601 timestamp}
**Reference standard**: reference/ (version/commit if available)
**Target**: {project path}
**Mode**: {report-only | report+generate}

## Summary
| Severity | Count |
|----------|-------|
| BLOCKER | {n} |
| HIGH | {n} |
| MEDIUM | {n} |
| LOW | {n} |

Conformance score: {conformant dimensions}/5 dimensions clean.

## Deviations (ranked)
| # | Severity | Dimension | Target (file:line) | Reference rule | Delta | Proposed fix |
|---|----------|-----------|--------------------|----------------|-------|--------------|
| 1 | BLOCKER | Constitution | ExampleService.ext:88 | NN-3 "all writes audited" | write path not audited | wrap with audit per reference pattern |
| 2 | HIGH | Patterns | ExampleEntity.ext:24 | canonical persistence pattern | diverges from standard | align to reference canonical example |
| … | | | | | | |

## Protected-area deviations (need the right reviewer)
{Sensitive paths in target not protected per reference — name file + category + required reviewer.}

## Reference-standard concerns
{If any deviation suggests the reference itself is wrong/stale, flag it here — do not conform blindly.}

## Next
{If report-only: stop here. If report+generate: proceed to Step 5.}
```

If mode is **report-only**, STOP here and surface the report.

### Step 5: Generate the conformance spec → plan → tasks

For the **actionable** deviations (exclude "reference is stale" concerns and items the user
defers), drive the roadmap pipeline to produce a conformance change set — **without implementing**:

1. **Spec** — write EXACTLY to `docs/sdd/specs/conformance/spec.md` — using the roadmap-create-spec
   structure, but sourced from the audit:
   - Problem statement = the ranked deviations
   - Deliverables = one MODIFIED entry per deviation (delta markers), citing the reference rule
   - Acceptance criteria = "dimension X now conforms to reference rule Y" (verifiable)
   - Out of scope = LOW deviations the user deferred; anything blocked on a stale-standard decision
   - Pattern references = the reference canonical examples to follow
2. Validate the spec size (`/validate-spec-size`) — if too large, split by severity or dimension.
3. **Plan** (`plan.md`) via roadmap-plan logic — phases grouped by file, each step citing the
   reference canonical example to match.
4. **Tasks** (`tasks.md`) via roadmap-tasks logic — atomic, with done-criteria = the audit
   check passes for that deviation.

Respect protected areas throughout: a deviation inside a protected area gets its checkpoint
recorded in the plan/tasks, not silently scheduled.

### Step 6: STOP before implementation (approval gate)

```
CHECKPOINT — Conformance ready for approval

Project: {project}
Deviations: BLOCKER {n} / HIGH {n} / MEDIUM {n} / LOW {n}
Generated: spec.md, plan.md, tasks.md  (docs/sdd/specs/conformance/)
Protected-area items needing a reviewer: {n}

Decision needed: Approve the conformance plan?
  [Approve] → run /roadmap-implement on this spec
  [Edit]    → adjust scope (defer deviations, split), regenerate
  [Report-only] → keep the audit report, discard generated spec/plan/tasks

Default if dismissed: Do not implement. Artifacts remain as a proposal.
```

Do NOT run `/roadmap-implement`. Implementation is a separate, explicitly-approved step.

## Rules

<rules>
  <rule severity="block">
    NEVER implement fixes in this workflow. It stops at an approved spec/plan/tasks; /roadmap-implement runs separately.
  </rule>
  <rule severity="block">
    NEVER report a deviation without a target `file:line` (or artifact anchor) AND the reference rule it violates.
  </rule>
  <rule severity="block">
    NEVER conform a project to the reference inside a protected area without recording the protected-area checkpoint and required reviewer.
  </rule>
  <rule severity="warn">
    If a deviation suggests the reference standard itself is wrong/stale, surface it — do not generate a conformance task that "fixes" the project to match a bad standard.
  </rule>
  <rule severity="warn">
    If BLOCKER count is 0 and only LOW deviations remain, say "substantially conformant" rather than manufacturing work.
  </rule>
</rules>

## Related

- `/build-reference-standard` — populate/refresh the reference this audits against
- `/validate-implementation` — checks a project against its own local docs/sdd (not the central standard)
- `/compare-spec-vs-implementation` — compares a spec to what was built
- `/roadmap-implement` — the approved-only step that executes the conformance plan
- `reference/README.md` — the reference standard concept and precedence

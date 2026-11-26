---
description: Decomposes spec into technical plan (plan.md). Breaks specification into technical steps, defines approach and architecture. Produces docs/sdd/specs/{feature-id}/plan.md.
---

# Workflow: /roadmap-plan

Decompose an accepted `spec.md` into a technical `plan.md` that answers HOW. The plan maps each deliverable to specific files, patterns, and implementation steps. Plan is reviewed BEFORE coding starts.

## When to run

- After `/roadmap-spec` has produced an accepted spec
- Spec status is "Accepted" or "Draft" with explicit user go-ahead
- Before any implementation work begins

## When NOT to run

- No spec exists for the feature-id — run `/roadmap-spec` first
- Spec has unresolved open questions or "Draft" status without user go-ahead
- Plan already exists and has been accepted — modify it instead of regenerating

## Prerequisites

- `docs/sdd/specs/{feature-id}/spec.md` exists and is accepted
- **Spec validated with `/spec-delta-markers`** — delta ratio >= 50%, no FORBIDDEN violations
- SDD bootstrap artifacts loaded:
  - `docs/sdd/constitution.md`
  - `docs/sdd/pattern-catalog.md`
  - `docs/sdd/glossary.md`
  - `docs/sdd/protected-areas.md`

## Input

- **Feature ID**: identifies which spec to decompose
- The spec itself provides all other inputs (deliverables, acceptance criteria, pattern references)

## Steps

### Step 1: Load context

Read the following files:

1. `docs/sdd/specs/{feature-id}/spec.md` — the accepted spec
2. `docs/sdd/constitution.md`
3. `docs/sdd/pattern-catalog.md`
4. `docs/sdd/glossary.md`
5. `docs/sdd/protected-areas.md`

Do NOT proceed until spec and all four SDD artifacts are loaded.

### Step 2: Read canonical examples

For each pattern reference cited in the spec, read the canonical example file at the specified line range. Understand the exact structure, annotations, imports, and conventions to replicate.

### Step 3: Read target files

For each deliverable in the spec, read the current state of the target file. Note:
- Current line count and structure
- What already exists vs what must be added
- Surrounding context (imports, class annotations, field ordering)

### Step 4: Generate plan.md

Create the file at `docs/sdd/specs/{feature-id}/plan.md` using this structure:

```markdown
# Plan: {Feature Name}

**Spec reference**: docs/sdd/specs/{feature-id}/spec.md
**Status**: Draft
**Priority**: {from spec}
**Dependencies**: {from spec}

---

## Current State

{Concise summary of what exists today for each target file. Based on Step 3 reading.}

## Implementation Approach

{High-level technical strategy. Which pattern(s) to follow. Why this approach.}

## Phases

### Phase N: {Phase Name}

**Objective**: {What this phase achieves}
**Files**: {List of files touched}

**Steps**:
1. {Concrete step with file path, line range, and what to do}
2. ...

**Verification**: {How to confirm this phase is complete — test command, inspection, etc.}

---

{Repeat for each phase. Keep phases small — 1-3 files each.}

## Protected Areas Impact

{For each protected area touched:}
- **Area**: {name}
- **Category**: {from protected-areas.md}
- **Action**: {what is being done}
- **Policy tier**: {ALLOWED | ALLOWED-WITH-REVIEW | RESTRICTED | FORBIDDEN}
- **Approval needed**: {yes/no and from whom}

## Risk Assessment

- **Risk level**: {Low | Medium | High}
- **Breaking changes**: {None | list}
- **Rollback strategy**: {How to reverse if needed}

## Acceptance Criteria Mapping

{Map each acceptance criterion from spec.md to the phase and step that satisfies it.}

| Criterion | Phase | Step | Verification |
|---|---|---|---|
| {AC from spec} | Phase N | Step M | {How to verify} |

## Open Questions

{List any ambiguities discovered while planning. If none: "None."}
```

### Step 5: Validate plan against spec

Verify:

1. Every deliverable from the spec has at least one phase covering it
2. Every acceptance criterion from the spec maps to at least one step
3. Protected area policies match what `protected-areas.md` states
4. No steps introduce out-of-scope changes (check against spec's "Out of Scope")
5. Phase ordering respects dependencies (independent phases first)
6. Verification steps are concrete (test command, file inspection, not vague)

If any check fails, revise the plan before presenting.

### Step 6: Present for review

Present the generated plan to the user with:

- Number of phases and estimated complexity
- Protected area impacts (if any)
- Risk assessment summary
- Open questions (if any)

**WAIT for user acceptance before proceeding to `/roadmap-tasks`.**

## Anti-patterns to avoid

- **Phantom phases**: Marking phases as "COMPLETED" in a newly generated plan. Status starts as Draft.
- **Spec drift**: Introducing deliverables not in the spec. If the plan reveals a gap, update the spec first.
- **Vague verification**: "Verify it works" is not a verification step. Cite a test command or inspection path.
- **Monolithic phase**: A single phase touching 5+ files. Break it down.
- **Scope creep**: "While we're here, also refactor X." Out-of-scope changes belong in a separate spec.

## Rules

<rules>
  <rule severity="block">
    NEVER generate a plan without an accepted spec. Spec gates plan.
  </rule>
  <rule severity="block">
    NEVER mark phases as COMPLETED in a newly generated plan. All phases start as "Pending".
  </rule>
  <rule severity="block">
    NEVER introduce deliverables not present in the spec. If the plan reveals a gap, surface it — do not silently expand scope.
  </rule>
  <rule severity="block">
    NEVER proceed past Step 6 without user acceptance. Plan acceptance gates /roadmap-tasks.
  </rule>
  <rule severity="warn">
    If plan exceeds 4 phases, the spec may be too large. Consider splitting.
  </rule>
</rules>

## Output

- `docs/sdd/specs/{feature-id}/plan.md` — the generated plan
- Console summary with phase count, risk level, and open questions

[REVIEW-1: Phase granularity calibrated for single-entity features (1-3 phases typical). Multi-entity or cross-module features may need 4+. Adjust per project.]

[REVIEW-2: Acceptance Criteria Mapping table is mandatory. Without it, plan-to-spec traceability is lost and /roadmap-tasks cannot decompose accurately.]

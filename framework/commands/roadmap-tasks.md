---
description: Breaks plan into implementable tasks (tasks.md). Decomposes plan.md into specific, actionable tasks organized by priority and dependencies. Produces docs/sdd/specs/{feature-id}/tasks.md.
---

# Workflow: /roadmap-tasks

Decompose an accepted `plan.md` into atomic, implementable tasks in `tasks.md`. Each task is small enough to be completed in a single session and verifiable independently. Tasks are the unit of work for `/roadmap-implement`.

## When to run

- After `/roadmap-plan` has produced an accepted plan
- Before any implementation work begins

## When NOT to run

- No plan exists for the feature-id — run `/roadmap-plan` first
- Plan has unresolved open questions without user go-ahead
- Tasks already exist and have been accepted — modify instead of regenerating

## Prerequisites

- `docs/sdd/specs/{feature-id}/spec.md` exists and is accepted
- `docs/sdd/specs/{feature-id}/plan.md` exists and is accepted
- SDD bootstrap artifacts loaded:
  - `docs/sdd/pattern-catalog.md`
  - `docs/sdd/protected-areas.md`

## Input

- **Feature ID**: identifies which plan to decompose
- The plan and spec together provide all other inputs

## Steps

### Step 1: Load context

Read the following files:

1. `docs/sdd/specs/{feature-id}/plan.md` — the accepted plan
2. `docs/sdd/specs/{feature-id}/spec.md` — for acceptance criteria cross-reference
3. `docs/sdd/pattern-catalog.md`
4. `docs/sdd/protected-areas.md`

Do NOT proceed until plan, spec, and SDD artifacts are loaded.

### Step 2: Identify task boundaries

For each phase in the plan, decompose into tasks following these rules:

- **One file per task** (preferred). If a change spans 2+ files with tight coupling, group them.
- **Each task has a single, verifiable outcome** — not "implement half the feature"
- **Tasks are ordered by dependency** — independent tasks first, dependent tasks after their prerequisites
- **Test tasks follow implementation tasks** for the same file

### Step 3: Generate tasks.md

Create the file at `docs/sdd/specs/{feature-id}/tasks.md` using this structure:

```markdown
# Tasks: {Feature Name}

**Spec reference**: docs/sdd/specs/{feature-id}/spec.md
**Plan reference**: docs/sdd/specs/{feature-id}/plan.md
**Status**: Draft
**Total tasks**: {N}

---

## Task {N}: {Short description}

**Status**: Pending
**Phase**: {Phase from plan.md}
**File(s)**: `{file path}`
**Depends on**: {Task IDs or "None"}
**Priority**: {High | Medium | Low}

**Description**: {What to do, concisely. Reference the plan phase and step.}

**Steps**:
1. {Atomic step}
2. ...

**Done criteria**:
- [ ] {Verifiable condition — file change, test pass, annotation present, etc.}
- [ ] ...

**Pattern reference**: {Canonical example path:line, if applicable}

---

{Repeat for each task.}

## Dependency Graph

{Text representation of task dependencies.}

Task 1 (independent)
Task 2 (independent)
Task 3 → depends on Task 1
Task 4 → depends on Task 3

## Acceptance Criteria Coverage

{Map each spec acceptance criterion to the task(s) that satisfy it.}

| Spec AC# | Task(s) | Status |
|---|---|---|
| AC 1 | Task 1, Task 3 | Pending |
| AC 2 | Task 2 | Pending |
```

### Step 4: Validate tasks against plan and spec

Verify:

1. Every phase in the plan has at least one task
2. Every acceptance criterion from the spec maps to at least one task
3. Task dependencies form a DAG (no circular dependencies)
4. No task introduces out-of-scope work (check against spec "Out of Scope")
5. Every task has at least one concrete done criterion (not vague)
6. All tasks start as "Pending" — none are pre-marked "Completed"
7. Pattern references point to real files

If any check fails, revise before presenting.

### Step 5: Present for review

Present the generated tasks to the user with:

- Total task count and dependency summary
- Which tasks are independent (can be parallelized)
- Which tasks touch protected areas (and their policy tier)

**WAIT for user acceptance before proceeding to `/roadmap-implement`.**

## Anti-patterns to avoid

- **Phantom completion**: Marking tasks as COMPLETED in a newly generated file. All tasks start as Pending.
- **Mega-task**: A task that changes 5+ things in multiple files. Decompose further.
- **Missing coverage**: A spec acceptance criterion with no corresponding task.
- **Circular dependency**: Task A depends on Task B depends on Task A.
- **Vague done criteria**: "Feature works" is not a done criterion. Be specific: annotation present, import added, and a test that *asserts the expected behavior*.
- **"Test passes" as the whole bar**: a green run is not correctness — weak tests accept wrong changes (see `EVIDENCE.md`). A done criterion that mentions tests must name what the test *verifies* (outcome asserted, negative/edge case covered), not just "tests pass". On critical paths, add an end-to-end/human verification criterion.

## Rules

<rules>
  <rule severity="block">
    NEVER generate tasks without an accepted plan. Plan gates tasks.
  </rule>
  <rule severity="block">
    NEVER mark tasks as COMPLETED in a newly generated file. All tasks start as "Pending".
  </rule>
  <rule severity="block">
    NEVER leave a spec acceptance criterion unmapped. Every AC must trace to at least one task.
  </rule>
  <rule severity="block">
    NEVER proceed past Step 5 without user acceptance. Task acceptance gates /roadmap-implement.
  </rule>
  <rule severity="warn">
    If total tasks exceed 10, the plan may be too large. Consider splitting the spec.
  </rule>
  <rule severity="warn">
    If a task has > 5 steps, it may be decomposable further.
  </rule>
</rules>

## Output

- `docs/sdd/specs/{feature-id}/tasks.md` — the generated tasks
- Console summary with task count, dependency graph, and AC coverage

[REVIEW-1: Task granularity calibrated for annotation-level changes. Larger features (new module, cross-cutting refactor) may need coarser tasks. Adjust per project.]

[REVIEW-2: Dependency graph is text-based. For complex features with 10+ tasks, consider a Mermaid diagram in tasks.md.]

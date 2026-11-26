---
description: Executes tasks respecting pattern catalog + protected areas. Implements tasks from tasks.md following established patterns. Produces code changes and updates task status.
---

# Workflow: /roadmap-implement

Execute accepted tasks from `tasks.md`, one at a time, respecting pattern catalog conventions and protected area policies. This is the only workflow in the roadmap pipeline that modifies source code.

## When to run

- After `/roadmap-tasks` has produced accepted tasks
- All upstream artifacts (spec, plan, tasks) are accepted

## When NOT to run

- No tasks exist — run `/roadmap-tasks` first
- Tasks have unresolved open questions without user go-ahead
- Spec, plan, or tasks are still in Draft without explicit user acceptance
- All tasks are already Completed

## Prerequisites

- `docs/sdd/specs/{feature-id}/spec.md` exists and is accepted
- `docs/sdd/specs/{feature-id}/plan.md` exists and is accepted
- `docs/sdd/specs/{feature-id}/tasks.md` exists and is accepted
- SDD bootstrap artifacts loaded:
  - `docs/sdd/pattern-catalog.md`
  - `docs/sdd/protected-areas.md`
  - `docs/sdd/glossary.md`
  - `docs/sdd/constitution.md`

## Steps

### Step 1: Load context

Read the following files:

1. `docs/sdd/specs/{feature-id}/tasks.md`
2. `docs/sdd/specs/{feature-id}/plan.md`
3. `docs/sdd/specs/{feature-id}/spec.md`
4. `docs/sdd/pattern-catalog.md`
5. `docs/sdd/protected-areas.md`
6. `docs/sdd/glossary.md`
7. `docs/sdd/constitution.md`

Do NOT proceed until all files are loaded.

### Step 2: Select next task

Pick the next task to implement following this order:

1. Tasks with status "Pending" whose dependencies are all "Completed"
2. Among eligible tasks, pick highest priority first
3. Among same priority, pick the one listed first in tasks.md

If no eligible task exists (all blocked or completed), report status and stop.

### Step 3: Read canonical example

For the selected task, read the canonical example file cited in its pattern reference. Understand the exact structure to replicate:

- Import statements
- Annotation syntax and parameter ordering
- Naming conventions
- Code style (spacing, line breaks, indentation)

### Step 4: Read target file

Read the current state of the file(s) to be modified. Note:

- Exact content around the insertion/modification point
- Existing imports
- Class-level annotations already present
- Field ordering

### Step 5: Protected area checkpoint

If the target file is in a protected area (check `protected-areas.md`):

1. State the area name and categories
2. State the proposed action and its policy tier
3. If RESTRICTED: request approval flow and WAIT
4. If FORBIDDEN: refuse and surface override flow
5. If ALLOWED or ALLOWED-WITH-REVIEW: state this and proceed

### Step 6: Implement the task

Make the code changes following these constraints:

- **Match the canonical example exactly** in structure, style, and conventions
- **Preserve existing code style** (indentation, spacing, import ordering)
- **Use glossary canonical terms** in any new names, comments, or strings
- **Add only what the task specifies** — no opportunistic refactoring, no "while I'm here" changes
- **Imports at the top of the file** — never in the middle
- **No new TODO comments** — the implementation must be complete

### Step 7: Verify done criteria

For each done criterion in the task:

1. Verify it is satisfied by the changes just made
2. If a done criterion requires a test to pass, state the test command
3. If a done criterion requires inspection, cite the file and line

If any criterion is NOT satisfied, revise the implementation before proceeding.

### Step 8: Update tasks.md

After successful implementation and verification:

1. Change the task status from "Pending" to "Completed"
2. Update the Acceptance Criteria Coverage table if applicable
3. Do NOT modify any other task's status

### Step 9: Report and continue

Report to the user:

- Which task was completed
- What files were changed
- Which done criteria were verified
- What the next eligible task is (if any)

Then ask:

- **Continue**: proceed to next task (loop back to Step 2)
- **Pause**: stop here, user will resume later
- **Review**: user wants to inspect changes before continuing

If all tasks are completed, proceed to Step 10.

### Step 10: Final validation (after all tasks completed)

When all tasks in tasks.md are "Completed":

1. Walk through every acceptance criterion from spec.md
2. Verify each one is satisfied by the implemented changes
3. Check that no TODO comments remain in changed files
4. Verify code compiles (if build tool is available)

Update tasks.md with a final summary section:

```markdown
## Implementation Summary

**Total tasks**: {N}
**Completed**: {N}
**Status**: All tasks completed
**Spec AC coverage**: {N}/{N} verified

### Files Changed

| File | Action | Task |
|---|---|---|
| {path} | {Modified/Created} | Task {N} |

### Remaining steps

- [ ] Code review
- [ ] Tests pass in CI
- [ ] PR submitted
```

Update plan.md phase statuses to "Completed".

### Step 11: Post-implementation conflict check (mandatory)

**Purpose**: Detect if any new parallel specs or code changes emerged during implementation that may conflict with what was just implemented.

**Process**:

1. **Execute the neighbor scan script**:

   ```bash
   bash .windsurf/scripts/scan-neighbors.sh spec {ticket-id} [branch-pattern]
   ```

2. **Compare with pre-implementation state**:
   - Check if new branches appeared since spec creation
   - Check if existing parallel specs have been merged or modified
   - Identify any conceptual overlap with newly active work

3. **Detect conflicts**. For each neighbor returned:
   - Identify domain concepts modified by THIS implementation
   - Compare with concepts in neighbor specs
   - Flag actual conflicts (same file modified, same API changed, same pattern divergence)

4. **Handle outcomes**:

   | Outcome | Action |
   |---------|--------|
   | No new neighbors | Proceed to final summary |
   | New neighbors, no conflict | Document and proceed |
   | New neighbors with conflict | STOP — present conflict to user for resolution |

5. **Record findings** in tasks.md under Implementation Summary:

   ```markdown
   ### Post-Implementation Conflict Check
   
   **Scan time**: {timestamp}
   **Active branches**: {N}
   **Conflicts detected**: {Yes/No}
   
   | Branch | Author | Overlap | Status |
   |--------|--------|---------|--------|
   | {branch} | {author} | {overlap or "none"} | {OK / CONFLICT} |
   ```

**If conflicts detected**:

1. List the specific files or concepts in conflict
2. Identify which implementation was merged first (if any)
3. Present resolution options:
   - Rebase and resolve
   - Coordinate with parallel spec author
   - Escalate to tech lead

Do NOT mark implementation as complete if unresolved conflicts exist.

Present final summary to the user.

## Anti-patterns to avoid

- **Batch implementation**: Implementing multiple tasks at once without verifying each. One task at a time.
- **Style drift**: Not reading the canonical example before implementing. Every task starts with Step 3.
- **Scope creep**: "While I'm here, I'll also fix this unrelated thing." No. Out-of-scope changes need a separate spec.
- **Silent protected area violation**: Modifying protected code without stating the policy tier. Always run Step 5.
- **Phantom verification**: Claiming done criteria are met without checking. Verify each one explicitly.
- **Pre-completed tasks**: Marking tasks as Completed without implementing them. Status reflects reality.
- **Conflict blindness**: Skipping the post-implementation conflict check (Step 11). Parallel work may have introduced conflicts during implementation.

## Rules

<rules>
  <rule severity="block">
    NEVER implement without accepted tasks. Tasks gate implementation.
  </rule>
  <rule severity="block">
    NEVER skip the protected area checkpoint (Step 5). Every file modification must be checked.
  </rule>
  <rule severity="block">
    NEVER implement a task whose dependencies are not Completed.
  </rule>
  <rule severity="block">
    NEVER modify files outside the task's declared file list without surfacing a checkpoint.
  </rule>
  <rule severity="block">
    NEVER mark a task Completed without verifying all its done criteria (Step 7).
  </rule>
  <rule severity="block">
    NEVER introduce out-of-scope changes. Check against spec "Out of Scope" section.
  </rule>
  <rule severity="warn">
    If implementation reveals the task is wrong or insufficient, pause and propose a task amendment rather than improvising.
  </rule>
  <rule severity="warn">
    If the canonical example has changed since the plan was written, surface the divergence before implementing.
  </rule>
  <rule severity="block">
    NEVER mark implementation complete without running the post-implementation conflict check (Step 11).
  </rule>
  <rule severity="block">
    NEVER proceed past conflict detection if conflicts exist. User must resolve or acknowledge conflicts first.
  </rule>
</rules>

## Output

- Modified source files as specified by each task
- Updated `docs/sdd/specs/{feature-id}/tasks.md` with task statuses and conflict check results
- Updated `docs/sdd/specs/{feature-id}/plan.md` phase statuses (after all tasks complete)
- Console summary per task and final summary after all tasks
- Post-implementation conflict check report (Step 11)

[REVIEW-1: One-task-at-a-time discipline is intentional. Batching increases risk of partial implementation and phantom verification. For trusted, low-risk tasks, user can choose "Continue" to stream through quickly.]

[REVIEW-2: Step 10 final validation is manual. For projects with CI, consider adding a "run tests" step. Currently omitted because not all projects have a working local test harness.]

[REVIEW-3: This workflow does not create PRs or commits. Post-implementation workflow (commit, PR, CI) is a separate concern. Add /roadmap-submit if needed.]

[REVIEW-4: Step 11 conflict check reuses the scan-neighbors.sh script from /roadmap-create-spec. This ensures consistency in parallel work detection. The check runs AFTER implementation to catch conflicts that emerged during the implementation window.]

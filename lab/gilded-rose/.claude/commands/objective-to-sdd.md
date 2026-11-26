---
description: Turn a fuzzy objective ("make it faster / more secure / cheaper / more reliable") into a diagnosis and a full remediation spec → plan → tasks. Maps the goal to objective packs, scans the code for root-cause findings, ranks them, and stops before implementation.
---

# Workflow: /objective-to-sdd

The **goal-driven** entry point. You state an outcome ("the app is slow"); the SDD figures out
*what* is blocking it (e.g., a list endpoint with no pagination, an N+1 query), and generates
the full change set to fix it.

Three entry points exist in this framework — this is the third:
- a **ticket** → `/roadmap-create-spec`
- a **structural standard** → `/audit-against-standard`
- an **objective/symptom** → **`/objective-to-sdd`** (this one)

It **stops before implementation**: you approve the plan, then `/roadmap-implement` runs.

## When to run

- You have an outcome, not a ticket: "make it faster", "make login secure", "cut DB cost"
- Post-incident hardening ("make this resilient")
- A quality-attribute sweep before a release

## When NOT to run

- You already know the exact change → use the normal roadmap pipeline
- The objective is a concrete feature request (not a quality attribute) → `/roadmap-create-spec`
- Pure structural conformance ("match our patterns") → `/audit-against-standard`

## Prerequisites

- Target codebase accessible
- `reference/objectives/` packs available (built-in: performance, security, reliability, cost,
  dependencies, observability, maintainability, accessibility; plus any custom packs).
  See `reference/objectives/README.md`.
- Recommended: `docs/sdd/pattern-catalog.md` + `docs/sdd/protected-areas.md` for fix direction
  and protected-area gating.

## Input

- **objective**: the goal in natural language ("the application is slow")
- **target**: path/scope to diagnose (default: whole project)
- **packs** (optional): force specific packs; default = auto-map from the objective
- **mode** (optional): `report-only` or `report+generate` — default **report+generate** (stop before implement)

## Steps

### Step 1: Interpret the objective → select packs

Map the stated objective to one or more objective packs:

| The user says… | Pack(s) |
|----------------|---------|
| slow, latency, timeout, scale, "too heavy" | performance (+ cost) |
| secure, auth, leak, vulnerable, hardening | security |
| flaky, crashes, resilient, outages, retries | reliability |
| expensive, bill, cost, spend, wasteful | cost (+ performance) |
| update/upgrade libs, outdated, CVE, EOL | dependencies |
| can't debug, no logs/metrics/traces, blind | observability |
| hard to change, messy, tech debt, refactor | maintainability |
| a11y, screen reader, keyboard, contrast, WCAG | accessibility (UI projects) |
| custom/org objective | matching `reference/objectives/{name}.md` |

If the objective is ambiguous, propose the mapping and confirm scope before scanning.
Custom packs of the same name override built-ins.

### Step 2: Load the pack(s)

Read each selected pack's diagnostic checks (ID, anti-pattern, how-to-detect, severity, impact,
fix direction). Merge check lists; note overlaps (e.g., PERF-01 and COST-07 both = pagination)
so a single root cause is not reported twice.

### Step 3: Diagnose the codebase (finds the root causes)

For every check, scan the target for the described signal. This is the step that "hits the
controller and sees there's no pagination."

Each finding records:
- The check ID (e.g., `PERF-01`)
- `file:line` evidence (the actual offending code)
- What is wrong vs what the pack wants
- Severity (from the pack; escalate if inside a protected/critical path)
- Estimated impact toward the objective
- Fix direction (cite a canonical example from `pattern-catalog.md` when one exists)

Favor **recall**: surface borderline hits at low confidence rather than miss them. Where
possible, corroborate with evidence (row counts, call counts, query plans) instead of guessing.

### Step 4: Rank and report

Rank findings BLOCKER > HIGH > MEDIUM > LOW. Write
`docs/sdd/objective-report-{objective}-{project}.md`:

```markdown
# Objective Diagnosis — "{objective}"  ({project})

**Diagnosed**: {ISO 8601 timestamp}
**Packs**: {performance, cost, ...}
**Target**: {scope}
**Mode**: {report-only | report+generate}

## Summary
| Severity | Count |
|----------|-------|
| BLOCKER | {n} |
| HIGH | {n} |
| MEDIUM | {n} |
| LOW | {n} |

Top drivers of "{objective}": {1–3 bullet headline findings}

## Findings (ranked)
| # | Check | Severity | file:line | What's wrong | Impact | Fix direction |
|---|-------|----------|-----------|--------------|--------|---------------|
| 1 | PERF-01 | HIGH | ExampleController.ext:42 | list() returns full table, no pagination | loads N rows every call | add pagination per canonical list pattern |
| 2 | PERF-02 | HIGH | ExampleService.ext:88 | N+1 loop over items | O(n) DB round-trips | batch fetch |
| … | | | | | | |

## Protected-area findings (need the right reviewer)
{Findings whose file:line is inside a protected area — name file + category + reviewer.}

## Deferred / low-confidence
{Borderline hits kept for transparency; user decides.}

## Next
{report-only → stop. report+generate → Step 5.}
```

If mode is **report-only**, STOP and surface the report.

### Step 5: Generate the remediation spec → plan → tasks

For the actionable findings (user can defer LOW / uncertain items), drive the roadmap pipeline
— **without implementing**:

1. **Spec** (`docs/sdd/specs/objective-{objective}-{n}/spec.md`), sourced from the diagnosis:
   - Problem statement = the objective + top ranked findings
   - Deliverables = one MODIFIED entry per finding (delta markers), each citing the check ID + fix direction
   - Acceptance criteria = objective-verifiable ("list endpoint paginates; response bounded", "no N+1 on this path")
   - Out of scope = deferred findings; anything needing a product/architecture decision
   - Pattern references = canonical examples the fixes should follow
2. `/validate-spec-size` — split by severity or by pack if too large.
3. **Plan** (`plan.md`) — phases grouped by file; each step cites the canonical fix pattern.
4. **Tasks** (`tasks.md`) — atomic; done-criteria = the check now passes at that `file:line`.

Respect protected areas: a fix inside a protected area records its checkpoint in the plan/tasks,
never scheduled silently.

### Step 6: STOP before implementation (approval gate)

```
CHECKPOINT — Remediation ready for approval

Objective: "{objective}"   Project: {project}
Findings: BLOCKER {n} / HIGH {n} / MEDIUM {n} / LOW {n}
Generated: spec.md, plan.md, tasks.md  (docs/sdd/specs/objective-{objective}-{n}/)
Protected-area items needing a reviewer: {n}

Decision needed: Approve the remediation plan?
  [Approve]     → run /roadmap-implement on this spec
  [Edit]        → defer findings / split, regenerate
  [Report-only] → keep the diagnosis, discard generated spec/plan/tasks

Default if dismissed: Do not implement. Artifacts remain a proposal.
```

Do NOT run `/roadmap-implement`. Implementation is a separate, explicitly-approved step.

## Rules

<rules>
  <rule severity="block">
    NEVER implement fixes here. This workflow stops at an approved spec/plan/tasks.
  </rule>
  <rule severity="block">
    NEVER report a finding without a `file:line` anchor AND the pack check ID it came from.
  </rule>
  <rule severity="block">
    NEVER weaken or skip a pack check to make a project "pass" — surface the finding.
  </rule>
  <rule severity="block">
    NEVER schedule a fix inside a protected area without recording the protected-area checkpoint + required reviewer.
  </rule>
  <rule severity="warn">
    If the objective maps to no pack, say so and offer to author a custom pack (reference/objectives/) rather than inventing findings ad hoc.
  </rule>
  <rule severity="warn">
    De-duplicate findings shared across packs (e.g., pagination in performance + cost) so one root cause = one task.
  </rule>
  <rule severity="warn">
    Prefer measurable evidence over speculation; mark speculative findings low-confidence.
  </rule>
</rules>

## Related

- `reference/objectives/` — the objective packs this consumes (and how to add your own)
- `/audit-against-standard` — structural-conformance sibling (same diagnose → spec/plan/tasks machinery)
- `/roadmap-implement` — the approved-only step that executes the remediation
- `/bootstrap-brownfield` — produces the pattern-catalog + protected-areas that sharpen fixes

---
description: The SDD conductor — the interactive front door. Assesses the project's SDD state, asks what you want to do, routes you to the right workflow, and executes the pipeline end to end, stopping only at the normal checkpoints and approvals.
---

# Workflow: /sdd

The guided entry point. Instead of remembering which of the 20-plus workflows to run, run
`/sdd`: it figures out where the project is, asks what you want, and drives the right path —
pausing at every checkpoint so you stay in control.

It **executes chaining** (runs the next workflow itself and follows the pipeline) but **never
skips a gate**: spec/plan/tasks acceptance, protected-area checkpoints, and the pre-implement
approval all still stop and wait for you.

## When to run

- Any time you're not sure what to do next
- As the normal way to start a piece of SDD work
- To resume an in-progress feature without hunting for the right step

## Steps

### Step 1: Assess state (honestly)

Read what actually exists — do not assume:
- **Calibrated?** Does `AGENTS.md` still contain `{placeholders}` / `[REVIEW]` markers? → not calibrated.
- **Bootstrapped?** Do `docs/sdd/constitution.md`, `pattern-catalog.md`, `glossary.md`, `protected-areas.md` exist?
- **Reference standard?** Is `sdd-eld/reference/` populated (for standard-conformance paths)?
- **In-progress work?** Any `docs/sdd/specs/*/` with `tasks.md` not all done?

Summarize the state in one line before asking anything.

**If not calibrated, run `/sdd-init` now** (it has its own confirmation checkpoint), then
continue here — the user should not have to invoke init separately. `/sdd` is the single
front door: one command takes an uncalibrated repo all the way through calibration → setup →
work → validation, pausing only at the normal gates.

### Step 2: Ask what you want (routed by state)

Present the options that make sense for the current state (offer setup first if incomplete):

| You want to… | Route |
|--------------|-------|
| Set up / calibrate this repo | `/sdd-init` → `/bootstrap-constitution` → `/bootstrap-brownfield` |
| Build a feature from a ticket | `/validate-ticket-quality` → `/roadmap-create-spec` → … |
| Bring the project up to the standard | `/audit-against-standard` |
| Achieve an objective / fix a symptom | `/objective-to-sdd` (e.g. "make it faster", "update the libs", "secure it") |
| Set / refresh the org standard | `/build-reference-standard` |
| Generate enforcement (CODEOWNERS/CI) | `/generate-enforcement` |
| Continue an in-progress spec | resume at the right roadmap step (see Step 4) |

If nothing is calibrated/bootstrapped and the user picks a work path, say so and offer to run
setup first.

### Step 3: Prerequisite check

Before entering the chosen path, verify its prerequisites and offer to satisfy any missing one:
- Work paths need calibration + bootstrap → if missing, run `/sdd-init` and `/bootstrap-*` first.
- `/audit-against-standard` needs a populated `reference/` → if empty, offer `/build-reference-standard`.
- `/roadmap-plan` needs an accepted spec + passing `/spec-delta-markers`; etc.

Never enter a path with unmet prerequisites — resolve or surface them.

### Step 4: Resume detection (for in-progress work)

If a spec is in progress, route to the correct step by artifact state:
- `spec.md` exists, not accepted → review/accept, then `/spec-delta-markers`, `/validate-spec-size`
- spec accepted, no `plan.md` → `/roadmap-plan`
- `plan.md` accepted, no `tasks.md` → `/roadmap-tasks`
- `tasks.md` with pending tasks → `/roadmap-implement` (next task)
- all tasks done → `/validate-implementation`, `/validate-artifact-staleness`, `/compare-spec-vs-implementation`

### Step 5: Execute the chain (checkpoints intact)

Run the path's workflows in order, **pausing at every mandatory checkpoint and approval**:
- Announce which workflow you are entering ("→ running /roadmap-plan").
- At each gate (spec/plan/tasks acceptance, protected-area, pre-implement), STOP and wait — do
  not auto-advance past a decision that is the user's to make.
- After each stage, briefly state what was produced and what the next stage is.
- On the pre-implement gate specifically: surface the plan and WAIT; only run `/roadmap-implement`
  after explicit approval.

### Step 6: Loop

When a path completes (or the user pauses), summarize what changed and ask "what next?" —
returning to Step 2. The conductor is a loop, not a one-shot.

## Rules

<rules>
  <rule severity="block">
    NEVER skip or auto-approve a checkpoint. The conductor moves you between gates; it does not remove them.
  </rule>
  <rule severity="block">
    NEVER run /roadmap-implement (the only code-touching step) without the explicit pre-implement approval.
  </rule>
  <rule severity="block">
    NEVER enter a path with unmet prerequisites — resolve them or surface the blocker.
  </rule>
  <rule severity="block">
    NEVER claim the project is calibrated/bootstrapped without checking the actual files (honest state, per EVIDENCE.md — avoid confidence performance).
  </rule>
  <rule severity="warn">
    Always announce which workflow you are entering, so routing is transparent, not a black box.
  </rule>
  <rule severity="warn">
    Resist rubber-stamping: at each gate, surface the specific decision and its risk so approval is a real choice.
  </rule>
</rules>

## Related

- `/sdd-init` — one-time calibration (the conductor sends you here if not calibrated)
- Entry paths it routes to: `/roadmap-create-spec` (ticket), `/audit-against-standard` (standard), `/objective-to-sdd` (objective)
- `QUICK-START.md` — the same pipeline written out by hand
- `checkpoint-discipline.md` — the gates the conductor respects

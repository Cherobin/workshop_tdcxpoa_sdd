---
description: Turn the documentary protected-areas action policies into technical enforcement — generate CODEOWNERS, branch-protection recommendations, and a CI gate that blocks unauthorized changes to protected paths. Output is a proposal; a human commits it.
---

# Workflow: /generate-enforcement

The action policies in `protected-areas.md` are **documentary** by default (an agent honors
them; nothing stops a human from ignoring them). This workflow derives **technical enforcement**
from them so RESTRICTED/FORBIDDEN paths get real teeth: CODEOWNERS review requirements,
branch-protection rules, and a CI gate.

Generated config is a **proposal** — a human reviews and commits it.

## When to run

- After `/bootstrap-brownfield` (or `/detect-protected-areas`) produced `protected-areas.md`
- When protected areas or reviewer teams change
- Onboarding enforcement into a repo that only had documentary policies

## When NOT to run

- No `protected-areas.md` yet → run the bootstrap first
- The repo host has no CODEOWNERS / branch-protection / CI support → generate the CI gate only

## Prerequisites

- `docs/sdd/protected-areas.md` (paths, categories, action policies)
- Reviewer mapping: which team owns each category. Source in order:
  1. `AGENTS.md` → Escalation paths
  2. `dependencies.yaml` → `owner` / team
  3. else **elicit** (ask who owns compliance / security / data-integrity / etc.)

## Input

- **host** (optional): `github` | `gitlab` | `generic` — default `generic` (with host notes)
- **output_root** (optional): where to write — default the target repo root + `docs/sdd/enforcement/`

## Steps

### Step 1: Load policies + reviewer mapping

Read `protected-areas.md` and resolve each **category → required reviewer team**:

| Category | Required reviewer (from escalation paths) |
|----------|-------------------------------------------|
| Compliance & Audit | compliance reviewer |
| Security & Cryptography | security reviewer |
| Business-Critical | product owner |
| Data Integrity | DBA / data owner |
| Export Control & Regulatory | legal / compliance |
| External Contract | consuming-team + API owner |

If a category has no mapped team, STOP and elicit it — never invent a reviewer.

### Step 2: Generate CODEOWNERS

For each protected path/glob, emit an owner line mapping it to its category's reviewer team(s).
When a path spans multiple categories, require **all** their teams (most-restrictive wins).

```
# GENERATED from docs/sdd/protected-areas.md — review before committing.
# Category: Security & Cryptography  → @{security-team}
src/**/crypto/**            @{security-team}
src/**/auth/**              @{security-team}
# Category: Compliance & Audit       → @{compliance-team}
src/**/audit/**             @{compliance-team} @{security-team}
```

Write to the host's CODEOWNERS location (`.github/CODEOWNERS`, `.gitlab/CODEOWNERS`, or
`CODEOWNERS` at root for `generic`).

### Step 3: Generate branch-protection recommendations

Write `docs/sdd/enforcement/branch-protection.md` — rules to apply on the protected branch(es):
- Require review from **Code Owners** (activates the CODEOWNERS above)
- Require the SDD CI gate (Step 4) to pass
- Require conversation resolution
- Restrict force-push and deletion
- (Optional) require signed commits for FORBIDDEN-heavy repos

Include host-specific notes (GitHub: Branch protection / Rulesets; GitLab: Push rules +
approval rules; generic: describe the equivalent).

### Step 4: Generate the CI gate

Write `docs/sdd/enforcement/ci-gate.md` with a **platform-neutral gate spec** (+ a sample job):

The gate inspects the PR/MR diff against `protected-areas.md` and enforces the action tier:
- Touches a **FORBIDDEN** path → **fail**, unless an approved entry exists in the Override
  Registry (from `action-policies.md`) referenced in the PR.
- Touches a **RESTRICTED** path → require the category's reviewer approval + a justification
  line; fail if missing.
- Touches **ALLOWED-WITH-REVIEW** → require the awareness flag; warn otherwise.
- **ALLOWED** → pass.

```
# pseudo — adapt to your CI
changed = diff(base, head)
for path in changed:
  area = lookup(path, protected-areas.md)
  if area.tier == FORBIDDEN and not override_approved(pr): fail(area)
  if area.tier == RESTRICTED and not reviewer_approved(pr, area.category): fail(area)
```

Provide a concrete sample for the chosen `host` (e.g., a CI job that runs a diff check script),
and note that the check should be a **required** status in branch protection (Step 3).

### Step 5: Emit the policy → mechanism map

Write `docs/sdd/enforcement/policy-to-mechanism.md` — the traceability table:

| Protected path | Category | Tier | CODEOWNERS | Branch rule | CI gate |
|----------------|----------|------|-----------|-------------|---------|
| src/**/crypto/** | Security | FORBIDDEN (weaken) | @{security-team} | code-owner review required | fail w/o override |
| … | | | | | |

This is the audit trail: every documentary policy now maps to a concrete mechanism.

### Step 6: Checkpoint

```
CHECKPOINT — Enforcement config generated (proposal)

Host: {github | gitlab | generic}
Generated:
  - CODEOWNERS ({N} rules)
  - docs/sdd/enforcement/branch-protection.md
  - docs/sdd/enforcement/ci-gate.md (+ sample job)
  - docs/sdd/enforcement/policy-to-mechanism.md

Unmapped categories (need a reviewer team): {list, or none}

Decision needed: Review and commit? Applying branch protection is itself a governance change.
Default if dismissed: Do not commit. Files remain a proposal.
```

## Rules

<rules>
  <rule severity="block">
    NEVER invent a reviewer team. If a category has no owner, elicit it before generating CODEOWNERS.
  </rule>
  <rule severity="block">
    NEVER generate a gate that lets a FORBIDDEN-path change pass without an approved override.
  </rule>
  <rule severity="block">
    NEVER auto-commit enforcement config or auto-apply branch protection — output is a proposal for human review.
  </rule>
  <rule severity="warn">
    Keep CODEOWNERS in sync with protected-areas.md — re-run when protected areas change (drift here silently weakens enforcement).
  </rule>
  <rule severity="warn">
    If the host lacks CODEOWNERS/branch protection, say so and lean on the CI gate as the primary control.
  </rule>
</rules>

## Related

- `detect-protected-areas` skill / `protected-areas.md` — the source policies
- `/audit-against-standard`, `/objective-to-sdd` — respect these same protected areas
- `AGENTS.md` Escalation paths — the reviewer mapping source
- `action-policies.md` (Override Registry) — how FORBIDDEN overrides are recorded

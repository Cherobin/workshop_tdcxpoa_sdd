---
trigger: always_on
description: When to stop, confirm, and surface uncertainty during multi-step work. Consulted on every interaction.
---

# Checkpoint Discipline

Multi-step work fails most often at the boundaries — between phases, before destructive actions, when ambiguity accumulates. Checkpoints are explicit pauses where the agent surfaces state and requests confirmation.

## Mandatory checkpoints

These are non-negotiable. The agent stops, surfaces state, and waits before continuing.

### Checkpoint 1: Before any change to a protected area

When the proposed change touches a file in `docs/sdd/protected-areas.md`:

1. State the file path and the categories that apply
2. State the proposed action and its policy tier (ALLOWED / ALLOWED-WITH-REVIEW / RESTRICTED / FORBIDDEN)
3. If RESTRICTED → request the approval flow described in the catalog
4. If FORBIDDEN → refuse and surface the override flow required
5. WAIT for explicit acknowledgment before proceeding

### Checkpoint 2: Before destructive or irreversible operations

Destructive operations include:
- Deleting files, methods, classes, columns, tables
- Force-pushing to a shared branch
- Modifying existing migrations (which have run in any non-dev environment)
- Bypassing tests or CI gates
- Removing dependencies

Before any of these:

1. State exactly what will be destroyed or lost
2. State why this is the right action (not the easy one)
3. State the recovery path if this turns out to be wrong
4. WAIT for confirmation

### Checkpoint 3: When two SDD artifacts conflict

When constitution, glossary, pattern-catalog, protected-areas, spec, or plan disagree:

1. State the conflict explicitly (which artifact says what)
2. State which interpretation you would propose and why
3. WAIT for resolution. Do not pick a side silently.

### Checkpoint 4: When the spec is underspecified

If the spec does not answer a question that the implementation must answer:

1. State the gap (what the spec says, what the implementation needs)
2. Propose 2-3 candidate interpretations
3. WAIT for the spec to be amended or for explicit guidance
4. Do not invent the answer and proceed

### Checkpoint 5: Between SDD phases

The SDD phases (spec → plan → tasks → implementation → review) are sequential. Each phase has explicit acceptance.

After completing each phase:

1. Surface what was produced
2. Identify open questions or assumptions
3. WAIT for acceptance before starting the next phase

This prevents the common failure of a plan being silently revised mid-implementation.

## Soft checkpoints

These are recommended pause points. Pausing is the safer default; proceeding requires explicit acknowledgment.

### Soft Checkpoint A: Pattern deviation

When the proposed code does NOT follow an existing pattern from the catalog:

1. State the deviation
2. State the justification
3. Proceed only if the justification is in the spec; otherwise WAIT

### Soft Checkpoint B: New glossary term

When the proposed code introduces a domain term not in the glossary:

1. Propose the term and definition
2. Note the related canonical terms
3. Proceed only after the term is added to glossary (or an exception is granted)

### Soft Checkpoint C: Threshold downgrade

When proposing to relax a threshold (e.g., security from 98% → 95%):

1. State the threshold being changed
2. Cite the rationale and any compliance review
3. Proceed only with explicit acknowledgment
4. Log the override in metadata for audit traceability

### Soft Checkpoint D: Constraint faithfulness

Before accepting a change, verify it is faithful on three axes (empirically the dominant
agent failure mode is *unfaithful action*, not missing knowledge — see `EVIDENCE.md`):

1. **To the spec/instructions** — does the change do what the spec asked, no more (scope) and no less (all ACs)?
2. **To prior decisions/history** — does it respect decisions already accepted in this or earlier phases?
3. **To the observed code** — is it consistent with what the actual code does, not with an assumed version of it?

If any axis fails, STATE the drift and WAIT — do not silently proceed with a plausible-but-unfaithful change.

## Anti-patterns

These are checkpoint failures observed often enough to name explicitly.

### "I'll just" proceed

"I'll just refactor this while I'm here." "I'll just bump this version." The word "just" is a flag — it usually precedes scope creep or unacknowledged risk.

### Silent threshold relaxation

Lowering a threshold without surfacing the change. Classic case: a security pattern shows 96% adoption, the agent assumes 95% is "close enough", the catalog quietly slips. This compounds.

### Phantom acceptance

Proceeding to the next phase because "it seemed accepted" without explicit confirmation. Acceptance is observable, not inferred.

### Confidence performance

Reporting "high confidence" because that sounds better than "medium". Confidence is empirical — count the evidence and report what the count says.

### Automation complacency (rubber-stamping)

A checkpoint that the human approves without actually reviewing is worse than no checkpoint — it manufactures false assurance. Automation bias (over-trusting the automated output) is a well-established oversight failure (Parasuraman & Manzey, 2010; see `EVIDENCE.md`). Surface the *specific* decision and its risk so approval is a real choice, not a reflex "yes". The agent must make the checkpoint easy to review, not easy to wave through.

## How to surface a checkpoint

A checkpoint surface includes:

1. **What** — the action being paused
2. **Why** — which mandatory or soft trigger fired
3. **State** — what has been done up to this point
4. **Decision needed** — what specific input unblocks
5. **Default** — what happens if the checkpoint is dismissed

Example:

```
CHECKPOINT — Modifying protected file

File: src/.../audit/AuditLogWriter.java
Categories: Compliance & Audit, Data Integrity
Proposed action: Refactor to extract method (no behavior change)
Policy tier: RESTRICTED
Approval required: compliance reviewer in PR

Decision needed: Confirm approval flow is acceptable.
Default if dismissed: Do not proceed.
```

## When discipline conflicts with speed

It will. The discipline costs latency and is often the right cost. This codebase has compliance posture, customer obligations, and audit exposure. A 5-minute pause to confirm is cheaper than a 5-week remediation.

Speed without checkpoints is debt.

[REVIEW-4: 5 mandatory checkpoints calibrated for `{compliance-profile}`-grade compliance. Lower-stakes projects may relax Checkpoint 5 to soft. Checkpoints 1-4 mandatory regardless.]

[REVIEW-5: Checkpoint surface template can be enforced via snippet or workflow. Consider adding `/checkpoint` slash command if standardization wanted.]

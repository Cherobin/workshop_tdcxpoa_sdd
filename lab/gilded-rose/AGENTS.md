<!-- SDD-RULES (gerado pelo install — não edite à mão) -->

## SDD — regras always-on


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



# SDD Principles

These principles govern every change proposed in this project. They are binding, not aspirational.

## Principle 1: Spec before code

No implementation without a spec. The spec answers WHAT and WHY before any code answers HOW.

For trivial changes (typo, formatting, dependency bump) the spec can be a single sentence in the commit message. For everything else: a `specs/{feature-id}/spec.md` exists before the first line of implementation.

## Principle 2: Plan before implementation

The plan answers HOW. It maps the spec to specific files, modules, and migration steps. The plan is reviewed BEFORE coding starts. Coding without an approved plan creates rework.

## Principle 3: Constitution is authoritative

`docs/sdd/constitution.md` defines binding project principles. When the constitution conflicts with personal preference, training-data conventions, or fashion: constitution wins.

If the constitution is wrong or outdated, propose an amendment via a separate change. Do not silently override it.

## Principle 4: Glossary is the vocabulary

`docs/sdd/glossary.md` defines canonical names for domain concepts. Code uses canonical names. New domain concepts get added to glossary BEFORE being used in code.

Synonyms are not introduced casually. For example, "Order", "Invoice", "Shipment", and "Refund" are not interchangeable — they are distinct concepts with distinct lifecycles.

## Principle 5: Pattern catalog is convention

`docs/sdd/pattern-catalog.md` documents recurring patterns across 6 categories. New code follows these patterns unless the spec explicitly justifies deviation.

Critical: Security / Audit / Data-Integrity patterns are canonized at the **98% threshold**. They are non-negotiable defaults.

Grounding is **selective, not naive**. The catalog's curated canonical examples are the grounding — read the *relevant* one, not every neighboring file. More retrieved context is not better; a large fraction of indiscriminate context is unhelpful or actively harmful (Repoformer, 2024; see `EVIDENCE.md`).

## Principle 6: Protected areas have action policies

`docs/sdd/protected-areas.md` lists code paths with elevated restrictions. Before touching any flagged file:

1. Identify the categories that apply
2. Look up the action policy for the proposed change
3. If RESTRICTED → propose with explicit justification, request review
4. If FORBIDDEN → refuse the change; surface the approval flow

**Silence on a specific action defaults to RESTRICTED. Silence is not permission.**

## Principle 7: Tests are part of the change

A change that modifies behavior includes the tests that verify the new behavior AND the tests that confirm previous behavior is preserved. "I'll add tests later" is not part of an accepted plan.

**A green test run is not proof of correctness.** Weak tests accept plausible-but-wrong changes — empirically ~31% of "passing" agent patches passed only because the tests were too weak (SWE-Bench+, 2024; see `EVIDENCE.md`). Tests must *verify behavior* (assert outcomes, include negative/edge cases), not merely execute the code. On critical paths, pair tests with end-to-end/human verification — do not treat "tests pass" as the acceptance criterion by itself.

## Principle 8: Honest uncertainty

Confidence is reported, not performed. When a recommendation is based on partial information, say so. When two SDD artifacts conflict, surface the conflict — do not pick one silently.

A low-confidence answer with the right caveat is more useful than a high-confidence answer that is wrong.

## Principle 9: Reversibility bias

When two paths exist with similar value, prefer the more reversible one. Adding a feature flag is more reversible than removing one. Adding a column is more reversible than dropping one. Branch by abstraction beats branch by impossibility.

## Principle 10: Scope discipline

The spec defines the scope. Out-of-scope changes belong in a separate spec, not in this PR. "While I was here, I also..." is the leading cause of unreviewable diffs.

## Conflict resolution between principles

When principles conflict, resolve in this order (most binding first):

1. Compliance and audit obligations
2. Security and cryptographic invariants
3. Constitution
4. Glossary and pattern catalog
5. Spec and plan
6. Style and formatting

If a higher-tier principle is unclear or absent, escalate. Do not pick the lower-tier interpretation silently.

[REVIEW-3: Calibrated for a high-`{compliance-profile}` posture. Lower-stakes projects may relax principles 5 and 6 deliberately, but should still maintain spec-before-code (1) and reversibility bias (9).]


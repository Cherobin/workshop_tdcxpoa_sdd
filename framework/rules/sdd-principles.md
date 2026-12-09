---
trigger: always_on
description: Core SDD principles governing all work in this project. Consulted on every interaction.
---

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

---
description: Populate or refresh the central reference standard (reference/) — the golden standard projects are audited against. Extract from a designated project, consolidate across projects, or elicit for greenfield. RESTRICTED — requires human review before it becomes authoritative.
---

# Workflow: /build-reference-standard

Populates `sdd-eld/reference/` — the central **golden standard** that
`/audit-against-standard` checks target projects against.

Changing the reference standard affects **every** project audited against it. This is a
**RESTRICTED** action: propose, surface, and get human approval before it becomes authoritative.

## When to run

- First time establishing an org/workspace standard
- After the standard evolves (new canonical pattern, retired convention)
- After `/bootstrap-multi-project` reveals a strong cross-project consensus worth canonizing

## When NOT to run

- To tweak a single project → use that project's `docs/sdd/`, not the reference
- Mid-audit → finish the audit; propose reference changes separately (don't move the goalposts)

## Prerequisites

- `sdd-eld/reference/` exists (ships with the framework; `README.md` explains it)
- For **extract** mode: the source project has a bootstrapped `docs/sdd/`
- For **consolidate** mode: 2+ projects have bootstrapped `docs/sdd/`

## Input

- **mode**: `extract` | `consolidate` | `elicit`
- **source** (extract): the project marked `is_reference: true` in `dependencies.yaml`, or a path
- **scope**: which artifacts to (re)build — default all five (constitution, glossary, pattern-catalog, protected-areas, coding-conventions)

## Steps

### Step 1: Determine mode and source

- If `dependencies.yaml` has a project with `is_reference: true`, default to **extract** from it.
- Else if multiple projects have `docs/sdd/`, offer **consolidate**.
- Else **elicit** (greenfield).

Confirm mode + source with the user before proceeding.

### Step 2: Gather candidate content

**Extract**: read the source project's `docs/sdd/{constitution,glossary,pattern-catalog,protected-areas,coding-conventions}.md`.

**Consolidate**: read the same artifacts across all registered projects. For each item:
- Patterns → keep the one with highest adoption / clearest canonical example; note dissent
- Glossary terms → keep the definition from the term's `canonical_source`; record aliases
- Protected-area categories → union of categories; strictest action policy wins
- Conventions → keep the majority convention; flag conflicts for human choice

**Elicit**: ask the standard-setting questions (non-negotiables, mandated patterns, compliance
profile, protected categories) and draft from answers.

### Step 3: Draft the reference artifacts

Write drafts (NOT yet authoritative) for each in-scope artifact:
- `reference/constitution.md` — non-negotiables every project must uphold
- `reference/glossary.md` — canonical vocabulary (may point at `shared/glossary.md`)
- `reference/pattern-catalog.md` — canonical patterns + canonical example refs
- `reference/protected-areas.md` — category definitions + action policies
- `reference/coding-conventions.md` — style/structure/security conventions

**Reuse the SAME templates as project-level artifacts** — do NOT invent a new shape. The
reference and per-project artifacts must be structurally identical so `/audit-against-standard`
compares like-for-like:
- pattern-catalog → `skills/analyze-codebase-patterns/references/output-template.md`
- glossary → `skills/extract-domain-terms/references/output-template.md`
- protected-areas → `skills/detect-protected-areas/references/output-template.md`
- constitution → the `/bootstrap-constitution` template
- coding-conventions → the `/bootstrap-coding-conventions` template

Each pattern/term/rule must carry provenance: which project(s) it came from and adoption level.

### Step 4: Consistency checks

- `reference/glossary.md` consistent with `shared/glossary.md` (no conflicting definitions)
- No pattern contradicts a constitution non-negotiable
- Protected-area categories align with the `detect-protected-areas` 6-category taxonomy
- Every canonical pattern cites at least one canonical example (or is flagged "example needed")

### Step 5: RESTRICTED checkpoint (mandatory)

```
CHECKPOINT — Reference Standard change

Mode: {extract | consolidate | elicit}
Source: {project(s) or elicited}
Artifacts drafted: {list}
Notable canonizations: {e.g., "Pattern X promoted from service-core (92% adoption)"}
Conflicts needing a human decision: {list, or none}

Policy tier: RESTRICTED (affects every audited project)
Approval required: tech lead (+ compliance if constitution/protected-areas changed)

Decision needed: Approve these as the authoritative reference standard?
Default if dismissed: Do not write. Drafts discarded.
```

WAIT for approval. Do NOT write authoritative files without it.

### Step 6: Write and record

On approval:
- Write the approved artifacts into `reference/`
- Record a short changelog entry (what changed, source, approver, date-from-args)
- Note that existing audits are now stale — recommend re-running `/audit-against-standard`

## Rules

<rules>
  <rule severity="block">
    NEVER write authoritative reference artifacts without the RESTRICTED checkpoint approval.
  </rule>
  <rule severity="block">
    NEVER canonize a pattern/term with no provenance. Every entry cites its source + adoption.
  </rule>
  <rule severity="block">
    NEVER let reference/glossary.md and shared/glossary.md diverge silently — reconcile or surface.
  </rule>
  <rule severity="warn">
    In consolidate mode, if a dimension has no majority (deep disagreement across projects), do NOT invent a winner — surface the conflict for a human decision.
  </rule>
  <rule severity="warn">
    If constitution or protected-areas change, flag that compliance review is also required.
  </rule>
</rules>

## Related

- `/audit-against-standard` — uses this standard to audit + conform target projects
- `/bootstrap-multi-project` — cross-project consensus that feeds consolidate mode
- `reference/README.md` — the reference standard concept and precedence

# Reference Standard (the "golden standard")

This folder holds the **central reference standard** — the authoritative "this is our way"
that projects are audited and conformed against. It is the *pasta padrão*: the SDD reads it,
scans a target project, finds the deviations, and drives the fixes to match it.

It is **empty by design in the shipped framework** — the standard is org-specific, not
generic. You populate it once with `/build-reference-standard`, then reuse it across projects.

## What lives here

Same shape as a project's `docs/sdd/`, but authoritative at the **workspace/org level**:

| File | Purpose |
|------|---------|
| `reference/constitution.md` | Non-negotiable principles every project must uphold |
| `reference/glossary.md` | Canonical vocabulary (aligns with `../shared/glossary.md`) |
| `reference/pattern-catalog.md` | The canonical patterns projects should follow |
| `reference/protected-areas.md` | Category definitions + action policies expected everywhere |
| `reference/coding-conventions.md` | Style/structure/security conventions |

> `../shared/glossary.md` is the vocabulary slice of this standard. Keep the two consistent —
> the glossary here may simply point at `shared/glossary.md`.

`reference/objectives/` holds **objective packs** — goal-oriented diagnostic checklists
(performance, security, reliability, cost; extend with your own). Where the artifacts above say
"our structural way," an objective pack says "what *fast* / *secure* looks like." They are
consumed by `/objective-to-sdd`. See `reference/objectives/README.md`.

## The two models (why this exists)

- **Auto-derived (per project)** — each project extracts and follows *its own* patterns
  (`/bootstrap-brownfield` → `docs/sdd/`). Goal: new code stays consistent with existing code
  in that project. This is the day-to-day brownfield-first flow and it still applies.
- **Reference standard (this folder)** — a golden standard defines "the org way," and
  projects are **audited and conformed** against it. Goal: consistency *across* projects,
  migrations, "bring project X up to standard."

The reference standard does **not** override day-to-day brownfield spec creation. It is used
specifically by the audit/conformance flow (and by `shared/glossary.md` precedence).

## Precedence (audit/conformance context)

When auditing a target project against this standard:

```
Compliance / Security invariants
        >  Reference Standard (this folder)   ← the target state
        >  Project-local docs/sdd/            ← where deviations are found
        >  Style
```

A gap between the target project and the reference is a **finding**, not a silent merge.
If the reference standard itself looks wrong or stale, surface that — do not conform a project
to a bad standard. Fix the standard via `/build-reference-standard`, then re-audit.

## How it is populated (`/build-reference-standard`)

Three modes:
1. **Extract** — designate one project as the golden source (`is_reference: true` in
   `dependencies.yaml`) and curate its `docs/sdd/` into `reference/`.
2. **Consolidate** — merge artifacts across several projects, promoting the most-adopted /
   canonical patterns and terms.
3. **Elicit** — for greenfield, author the standard from principles.

Populating (or changing) the reference standard is a **RESTRICTED** action — it affects every
project audited against it. It requires human review before becoming authoritative.

## How it is used (`/audit-against-standard`)

Point the SDD at a target project. It:
1. Loads this reference standard + the target project (its `docs/sdd/` and/or its code)
2. Compares dimension by dimension (patterns, glossary, conventions, protected areas, constitution)
3. Emits a ranked **deviation report** (each finding cites `file:line` and the reference rule)
4. Generates a **conformance spec → plan → tasks** for the actionable deviations, and **stops
   before implementation** (human approves, then `/roadmap-implement` runs)

## Related

- `/build-reference-standard` — populate/refresh this folder
- `/audit-against-standard` — audit + conform a target project against it
- `../shared/glossary.md` — the shared vocabulary slice
- `../dependencies.yaml` — mark the golden source with `is_reference: true`

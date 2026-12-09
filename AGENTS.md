# AGENTS.md — SDD Bootstrap — Project Context

This file is loaded at the start of every session. It provides project context, SDD artifact locations, and working agreements for AI agents (Claude, Cursor, Copilot Chat, and other AI agents) operating on this codebase.

Keep this file tight. Anything that grows beyond a quick reference belongs in the dedicated artifact under `docs/sdd/`.

## Project context

This is a brownfield `{primary-language}` / `{framework}` codebase in the `{domain}` domain. The codebase predates Spec-Driven Development. SDD is being introduced incrementally via this bootstrap framework.

- **Primary languages**: `{primary-language}` (note any version splits or in-progress migrations)
- **Persistence**: `{datastore}` (list primary and any legacy stores)
- **Compliance posture**: `{compliance-profile}` (e.g., SOC2, ISO 27001, GDPR — calibrate per project)

## SDD artifact locations

All SDD artifacts live in `docs/sdd/`. Always read the relevant artifact BEFORE proposing changes.

| Artifact | Purpose |
|---|---|
| `docs/sdd/constitution.md` | Authoritative project principles |
| `docs/sdd/glossary.md` | Canonical domain vocabulary + aliases |
| `docs/sdd/pattern-catalog.md` | Recurring code patterns (6 categories) |
| `docs/sdd/protected-areas.md` | Protected code paths with action policies |
| `docs/sdd/architecture.md` | Module architecture and boundaries |
| `docs/sdd/tech-stack.md` | Technology decisions and versions |
| `docs/sdd/coding-conventions.md` | Style and structural conventions |
| `docs/sdd/module-structure.md` | How modules compose |
| `docs/sdd/development-patterns.md` | Common implementation patterns |

Per-feature specs live in `docs/sdd/specs/{feature-id}/`:
- `spec.md` — what and why
- `plan.md` — how (technical plan)
- `tasks.md` — decomposed work items

## Reference standard (org-level)

`sdd-eld/reference/` holds the **central reference standard** — the authoritative "our way"
that projects are audited and conformed against (constitution, glossary, pattern-catalog,
protected-areas, coding-conventions at the org level). It is populated by
`/build-reference-standard` and consumed by `/audit-against-standard`.

`sdd-eld/reference/objectives/` holds **objective packs** — goal-oriented diagnostic
checklists (performance, security, reliability, cost, dependencies, observability,
maintainability, accessibility; extend with your own) consumed by `/objective-to-sdd` to
diagnose a codebase against an outcome.

This does not replace per-project `docs/sdd/` (still the day-to-day brownfield-first source).
It is the target state for cross-project conformance. See `reference/README.md`.

## Skills available

Located in `skills/`. Each is a folder with `SKILL.md` + `references/`.

- `analyze-codebase-patterns/` — extracts patterns → `pattern-catalog.md`
- `extract-domain-terms/` — extracts vocabulary → `glossary.md`
- `detect-protected-areas/` — identifies sensitive paths → `protected-areas.md`

## Workflows (slash commands)

Located in `.windsurf/workflows/`. Invoke with `/{name}`.

**Start here** — one command: **`/sdd`**
- `/sdd` — the conductor and single front door. Assesses state, asks what you want, routes, and runs the whole pipeline (checkpoints intact). Takes an uncalibrated repo all the way through: it runs `/sdd-init` itself when needed. When in doubt, run this.
- `/sdd-init` — one-time calibration only (detect stack, elicit domain/compliance, fill AGENTS.md placeholders, scaffold docs/sdd/). Use directly only if you want to calibrate without being conducted onward.

**Bootstrap workflows**:
- `/sdd-init` — calibrate the framework to this project (detect stack, elicit domain/compliance, resolve placeholders)
- `/auto-sdd-bootstrap` — Automatically execute complete SDD bootstrap and spec creation from ticket
- `/bootstrap-multi-project` — discover workspace projects and bootstrap docs/sdd/ in each, in one execution
- `/bootstrap-brownfield` — run all 3 skills in sequence for single project
- `/bootstrap-constitution` — produce initial constitution from product context
- `/bootstrap-coding-conventions` — extract and document coding conventions from codebase
- `/bootstrap-glossary` — run extract-domain-terms and review output
- `/bootstrap-select-examples` — pick canonical examples from existing code
- `/bootstrap-generate-examples` — generate new examples for thin areas
- `/bootstrap-business-rules` — extract business-rule candidates (BR-CAND-*) as a curation queue
- `/build-reference-standard` — populate/refresh the central reference standard (reference/)

**Roadmap workflows**:
- `/roadmap-create-spec` — generate spec.md from a ticket
- `/roadmap-plan` — decompose spec into technical plan
- `/roadmap-tasks` — break plan into implementable tasks
- `/roadmap-implement` — execute tasks respecting patterns + protected areas

**Validation workflows**:
- `/validate-ticket-quality` — validate ticket information before spec creation (gates /roadmap-create-spec)
- `/validate-spec-size` — enforce 200-instruction ceiling + complexity scoring
- `/spec-delta-markers` — enforce brownfield-first delta markers (ADDED/MODIFIED/REMOVED) in specs
- `/validate-implementation` — validate code against patterns, constitution, and protected areas
- `/validate-artifact-staleness` — detect and update SDD artifacts that drifted after implementation
- `/validate-business-rules` — validate BR-CAND-* candidates against current code before curation
- `/audit-against-standard` — audit a project against the reference standard, report deviations, generate conformance spec/plan/tasks
- `/objective-to-sdd` — turn a fuzzy objective (fast/secure/cheap/reliable) into a diagnosis + remediation spec/plan/tasks

**Utility workflows**:
- `/sdd` — conductor / interactive front door (assess state → ask → route → run with checkpoints)
- `/ticket-to-sdd` — Bootstrap SDD from ticket JSON - extract code, initialize SDD artifacts, and create spec
- `/compare-spec-vs-implementation` — Compare spec generated from ticket vs actual developer implementation
- `/generate-enforcement` — derive CODEOWNERS + branch-protection + CI gate from protected-areas.md (documentary policies → technical enforcement)

Total: 27 workflows (11 bootstrap, 4 roadmap, 8 validation, 4 utility). New to a repo? Run `/sdd-init`, then `/sdd`.

Three entry points into the pipeline: a **ticket** (`/roadmap-create-spec`), a **structural standard** (`/audit-against-standard`), or an **objective/symptom** (`/objective-to-sdd`). All converge on spec → plan → tasks → implement.

## Working agreements (binding)

1. **Read before write**. Load relevant SDD artifacts BEFORE proposing any change. Cite which artifact informed the decision.

2. **Glossary first**. Naming uses canonical terms from `glossary.md`. If a needed term is missing, propose adding it BEFORE using it.

3. **Patterns over invention**. If `pattern-catalog.md` has a pattern for what you are building, follow it. Deviation requires explicit justification in the spec.

4. **Protected areas need acknowledgment**. Before touching any file in `protected-areas.md`, state which categories apply, which actions are RESTRICTED / FORBIDDEN, and which approval flow you are following.

5. **Ambiguity surfaces upward**. When a spec is underspecified or two SDD artifacts conflict, stop and ask. Do not guess.

6. **Honest uncertainty**. Confidence ratings (high / medium / low) reflect actual evidence. Low confidence is not a failure — it is a signal.

7. **Diff scope discipline**. Stay within the spec's declared scope. Out-of-scope changes get a separate spec, not a stowaway commit.

## Escalation paths

| Concern | Approval path |
|---|---|
| Compliance question | Compliance reviewer in PR + link to relevant `{compliance-profile}` control |
| Security / crypto change | Security reviewer in PR |
| Business-rule enforcement change | Product owner approval |
| Regulatory / legal change | Legal / compliance approval with regulatory citation |
| Migration / data integrity | DBA reviewer + runbook |

## Failure modes to avoid

- Generating code from training data when SDD artifacts contradict
- Inventing new vocabulary when glossary has a canonical term
- Silently lowering thresholds (e.g., security 98% → 95%) without explicit override + justification
- Declaring "validation passed" without actually running self-validation
- Continuing past a mandatory checkpoint without acknowledgment
- Creating specs from ambiguous tickets without running `/validate-ticket-quality` first
- Interpreting vague terms like "schema", "create", "fix" without clarification

## Framework Updates

This project consumes the centralized SDD framework from `sdd-eld/`.

**Update mechanism**:
1. Framework changes committed to `sdd-eld/` repo
2. Projects pull latest framework version via manual sync
3. Local outputs in `docs/sdd/` remain project-specific
4. Shared terms from `shared/glossary.md` take precedence over local

**Override mechanism**:
- Local overrides allowed in `docs/sdd/overrides/` (exception, not rule)
- Document rationale for any override in override file
- Review override necessity during framework updates
- Overrides require tech lead approval

**Cross-project dependencies**:
- See `dependencies.yaml` for project dependency graph
- Breaking changes to contracts require approval from consuming projects
- Shared canonical terms defined in `shared/glossary.md`

## Design rationale

`EVIDENCE.md` (repo root) grounds the framework's design choices in the research literature and
is honest about what is proven vs merely well-motivated. Consult it before claiming a benefit or
changing a core mechanism (glossary, checkpoints, patterns-over-invention, test adequacy).

## When in doubt

Re-read the constitution. If the constitution does not answer, ask. If asking is not possible, prefer the safer and more reversible action.

[REVIEW-1: The Project context section is example content. Replace the `{primary-language}`, `{framework}`, `{domain}`, `{datastore}`, and `{compliance-profile}` placeholders with the actual codebase reality during first run.]

[REVIEW-2: Escalation paths use placeholder roles. Replace with named teams or distribution lists per your `{team}` conventions.]

[REVIEW-3: Framework update mechanism is manual-pull per sprint. Consider automation tooling for multi-project propagation in future sprints.]

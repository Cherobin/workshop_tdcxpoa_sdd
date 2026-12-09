# Objective Packs

An **objective pack** turns a fuzzy goal ("make it fast", "make it secure") into a concrete
**diagnostic checklist** the SDD can run against a codebase. It answers: *for this objective,
where do I look and what does "good" mean?*

Objective packs are consumed by `/objective-to-sdd`: it maps your stated goal to one or more
packs, diagnoses the code against the pack's checks, ranks the findings, and generates a
remediation spec → plan → tasks (stopping before implementation).

## Built-in vs custom

- **Built-in** packs ship with the framework (start working on day one):
  - `performance.md` — pagination, N+1, indexes, caching, over-fetching, chatty I/O, timeouts
  - `security.md` — authz, input validation, secrets, injection, sensitive-data exposure
  - `reliability.md` — timeouts, retries/backoff, circuit breakers, idempotency, error handling
  - `cost.md` — expensive/redundant queries, unbounded growth, chattiness, polling-vs-events
  - `dependencies.md` — outdated/vulnerable/EOL libs, lockfiles, coordinated shared-lib upgrades
  - `observability.md` — structured logging, correlation ids, metrics, tracing, health signals
  - `maintainability.md` — long/complex code, duplication, coupling, test coverage, debt markers
  - `accessibility.md` — alt text, labels, contrast, keyboard/ARIA (UI/frontend projects)
- **Custom** packs: drop your own `reference/objectives/{name}.md` following the schema below.
  Org-specific goals ("accessibility", "our SLA budget", "multi-region correctness") live here.

Custom packs take precedence over a built-in of the same name (override), and add to the set
otherwise. Populating/changing packs is subject to the same RESTRICTED review as the rest of
the reference standard when a pack encodes policy (e.g., security).

## Pack schema

Each pack is a markdown file with frontmatter + a checks table. Keep checks **language-neutral**
(describe the anti-pattern and how to detect it; the diagnosis adapts to `{primary-language}`).

```markdown
---
objective: performance
severity_default: medium
---
# Objective: Performance

## Intent
{One line: what this objective optimizes for.}

## Diagnostic checks
| ID | Anti-pattern (what's wrong) | How to detect | Severity | Impact | Fix direction |
|----|----------------------------|---------------|----------|--------|---------------|
| PERF-01 | List endpoint without pagination | Handler returns a full collection; no page/size/limit/cursor param | HIGH | Loads whole table; grows unbounded | Add pagination following the canonical list pattern |
| ... | | | | | |

## Notes
{Optional: false-positive guidance, when a check does NOT apply.}
```

Field meaning:
- **ID** — stable prefix per pack (`PERF-`, `SEC-`, `REL-`, `COST-`), so findings are traceable.
- **How to detect** — the concrete signal a scan looks for. Prefer structural signals over vibes.
- **Severity** — BLOCKER / HIGH / MEDIUM / LOW (see `/objective-to-sdd` ranking).
- **Impact** — why it matters for the objective (used to prioritize + estimate value).
- **Fix direction** — the pattern to apply; ideally points at a canonical example.

## How it relates to the reference standard

Objective packs are the **goal-oriented** slice of the reference standard. Where
`reference/pattern-catalog.md` says "this is our structural way," an objective pack says "this
is what *fast* / *secure* looks like." Both feed the same diagnose → findings → spec/plan/tasks
machinery; only the target differs.

## Related

- `/objective-to-sdd` — run an objective against a project
- `/audit-against-standard` — the structural-conformance sibling
- `reference/README.md` — the reference standard concept and precedence

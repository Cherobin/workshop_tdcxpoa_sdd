---
objective: maintainability
severity_default: medium
---
# Objective: Maintainability

## Intent
Make the code easy and safe to change: readable, tested, low-coupling, no accumulating debt.

## Diagnostic checks
| ID | Anti-pattern (what's wrong) | How to detect | Severity | Impact | Fix direction |
|----|----------------------------|---------------|----------|--------|---------------|
| MNT-01 | Overly long function | Function/method far beyond the codebase norm in length | MEDIUM | Hard to read/test/change | Extract cohesive smaller units |
| MNT-02 | High complexity / deep nesting | Many branches / deep `if`/loop nesting | MEDIUM | Bug-prone, hard to reason about | Simplify; guard clauses; early returns |
| MNT-03 | Duplicated code | The same block repeated across files | MEDIUM | Fixes must be made in many places | Extract a shared helper |
| MNT-04 | God class / module | One unit with many unrelated responsibilities | MEDIUM | Change ripples; hard to test | Split by responsibility |
| MNT-05 | Low test coverage on critical paths | Changed/critical code with no tests | HIGH | Changes are unsafe (Principle 7) | Add tests for behavior + regression |
| MNT-06 | Dead / unreachable code | Unused functions, unreachable branches | LOW | Confusion, rot | Remove (confirm no dynamic use) |
| MNT-07 | Magic numbers/strings | Unexplained literals in logic | LOW | Unclear intent, error-prone | Name as constants |
| MNT-08 | Tight coupling to concretes | Direct construction of concrete deps where abstraction is needed | MEDIUM | Hard to test/swap | Depend on an abstraction (inject) |
| MNT-09 | Naming drift vs glossary | Identifiers use non-canonical/ambiguous domain terms | LOW | Vocabulary confusion | Rename to canonical glossary terms |
| MNT-10 | Accumulating debt markers | Many `TODO`/`FIXME`/`HACK` without tickets | LOW | Invisible debt | Convert to tracked items or resolve |
| MNT-11 | Public API without docs | Exported/public surface with no doc comments | LOW | Misuse, onboarding cost | Document the public contract |

## Notes
- MNT-09 ties to the glossary; prefer canonical terms from `docs/sdd/glossary.md`.
- "Long"/"complex" thresholds are relative to the project — calibrate to the codebase norm,
  not an absolute number.

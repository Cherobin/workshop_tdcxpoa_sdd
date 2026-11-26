---
objective: dependencies
severity_default: medium
---
# Objective: Dependencies / currency

## Intent
Keep third-party and internal libraries current, secure, reproducible, and safe to upgrade.

> Dependency changes are **RESTRICTED** (see `reference/protected-areas.md` /
> `action-policies.md`) and removals are a destructive-op checkpoint. Upgrades ship WITH the
> tests that prove behavior is preserved (Principle 7).

## Diagnostic checks
| ID | Anti-pattern (what's wrong) | How to detect | Severity | Impact | Fix direction |
|----|----------------------------|---------------|----------|--------|---------------|
| DEP-01 | Outdated dependency | Installed version is behind the latest stable minor/patch (compare manifest/lockfile vs registry) | MEDIUM | Missing fixes/features; upgrade debt grows | Bump to latest stable minor/patch; run tests |
| DEP-02 | Known vulnerability (CVE/advisory) | Dependency version matches a published security advisory | BLOCKER | Exploitable vulnerability | Upgrade to the patched version urgently; if none, mitigate/replace |
| DEP-03 | End-of-life / unmaintained | No releases for a long window / repo archived / EOL announced | HIGH | No future fixes, growing risk | Plan migration to a maintained alternative |
| DEP-04 | Duplicate / conflicting versions | Two versions of the same lib resolved in the tree | MEDIUM | Bloat, subtle bugs, classpath/module conflicts | Converge on one version; align constraints |
| DEP-05 | Major version behind | A breaking major is available; project pinned to an old major | HIGH | Compounding migration cost | Plan a staged major-version migration (branch by abstraction) |
| DEP-06 | Shared internal lib upgrade needs coordinated consumers | The upgraded lib has `consumed_by` entries in `dependencies.yaml` | HIGH | Breaks consumers if upgraded in isolation | Sequence: upgrade the lib, then each consumer per its breaking-change policy |
| DEP-07 | Missing / uncommitted lockfile | No lockfile, or it is not committed | HIGH | Non-reproducible builds; drift between envs | Commit a lockfile; pin resolved versions |
| DEP-08 | Floating/unpinned production versions | Prod deps use open ranges (`^`, `latest`, `+`) | MEDIUM | Surprise upgrades break prod | Pin exact versions for production deps |
| DEP-09 | Vulnerable/heavy transitive | A transitive dependency is vulnerable or unexpectedly large | MEDIUM | Inherited risk/bloat | Force a safe transitive version; or replace the parent |
| DEP-10 | Unused / redundant dependency | Declared dependency not referenced in code | LOW | Bloat, larger attack surface | Remove (destructive checkpoint) after confirming no dynamic use |
| DEP-11 | License incompatibility | A dependency's license conflicts with project policy | HIGH | Legal/compliance exposure | Replace, or get an approved exception |

## Notes
- **Ordering**: upgrade shared/internal libs and transitives before their consumers; one major
  per phase; group patch/minor upgrades, isolate each major.
- **Cross-project**: always consult `dependencies.yaml` → `consumed_by` and `contracts` before
  upgrading a shared library — a "small bump" may be a breaking change for a consumer.
- DEP-10 removals go through the destructive-operation checkpoint (state recovery path first).
- CVE data (DEP-02/09) requires an advisory source; if none is available, say so rather than
  claiming "no vulnerabilities."

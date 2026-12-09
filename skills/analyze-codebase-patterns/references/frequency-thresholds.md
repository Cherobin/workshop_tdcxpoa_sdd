# Frequency Thresholds

Defines when a recurring code construct becomes a documented "pattern" vs. a coincidence.

## Threshold ladder

| Category | Threshold | Rationale |
|---|---|---|
| Architectural | 70% | Layering varies legitimately at module boundaries |
| Persistence | 85% | Strong convention expected; breaks indicate tech debt |
| API contracts | 80% | Some endpoints legitimately deviate (legacy, internal) |
| Cross-cutting | 65% | Most permissive — many concerns are optional |
| Security / Audit / Data-integrity | **98%** | High-compliance rigor; gaps are vulnerabilities |
| {domain}-specific | 80% within scope | Apply only inside domain_scope |

## Why 98% for security / audit / data-integrity

More strict than the 95% typically cited in academic literature. Justification:

**1. Compliance posture** — a high-compliance profile (`{compliance-profile}` — e.g., SOC2, ISO 27001, GDPR; calibrate per project) does not tolerate "most files are secure." A single unauthenticated mutating endpoint, a missing audit log, or one unencrypted PII field can trigger an audit finding.

**2. Adversarial completeness** — Attackers find the 5% gap, not the 95% baseline. Patterns that are "mostly applied" leave shaped attack surfaces.

**3. AI agent generalization** — When an AI sees a 95% pattern, it can correctly identify the convention but generate code that fits the 5% deviation (LLMs sample from the distribution). 98% reduces non-conforming generation by ~order of magnitude.

**4. Manual remediation feasibility** — At 98% in 1000-file codebase, 2% gap = 20 files (sprint-fixable). At 90%, 10% gap = 100 files (separate project).

**5. Defense-in-depth alignment** — Security patterns are layered. Each gap reduces marginal value of subsequent layers. 98% per layer keeps multiplied confidence high.

## Anti-thresholds: when NOT to canonize

Even if frequency above threshold, do NOT canonize when:

**1. The pattern is a known anti-pattern** — e.g., 90% of repositories use raw low-level data access instead of the project's sanctioned ORM/repository abstraction. This is tech debt, not a pattern.

**2. The pattern is a deprecated framework convention** — e.g., 80% of files use a superseded framework API mid-migration. Document the migration TARGET, not legacy state.

**3. The high frequency reflects copy-paste, not intent** — Identical code blocks across files with different domains, no shared abstraction. Duplication, not pattern.

**4. The pattern only exists in generated/derived code** — Always exclude generated sources from numerator AND denominator.

## Calculating frequency correctly

```
Frequency = (files exhibiting pattern) / (files where pattern is APPLICABLE)
```

NOT `(files exhibiting) / (all files in repo)` ❌

**Example**: "Repositories use the framework's derived-query convention"
- Numerator: repository files using derived queries
- Denominator: ONLY repository files (not entities, not controllers)

If you cannot define "applicable scope" clearly, the pattern is not well-formed. Re-state before measuring.

[REVIEW-7: For a core-domain category, "applicable scope" for domain patterns may not be by package alone. May be by annotation/marker, interface implementation, or build/runtime profile. Decide scope-determination rule during first run and document in catalog metadata.]

## Edge cases

**Cohort sizes < 10 files**: Do not derive percentages. Note absolute counts: "Found in 4 of 5 controllers" rather than "80%". Small denominators are statistically noisy.

**Multi-pattern files**: A file may exhibit 5 patterns. Count it 5 times in relevant numerators. Do NOT pick a primary pattern.

**Generated code**: Always exclude `target/`, `build/`, `**/generated/**`, and any code-generator or mapper-derived output. Generated patterns are not human convention.

**Test code**: By default exclude. Test patterns are separate concern (test conventions).

**Migration in progress**: If active migration (60% new API, 40% legacy API), document BOTH and label "in migration". Do not pick one as canonical.

## Confidence ratings

| Cohort size (denominator) | Confidence |
|---|---|
| ≥ 50 | high |
| 10-49 | medium |
| < 10 | low |

Patterns with low confidence MUST be labeled in catalog. May be promoted in subsequent runs.

## Threshold violations: do not silently lower

If stakeholder requests lowering security/audit/data-integrity threshold to 95%, do NOT comply silently. Require:
1. Written justification logged in catalog metadata
2. Explicit acknowledgment that project posture is non-high-compliance-grade
3. Re-run with relaxed threshold AS DELIBERATE CONFIGURATION change, not default

The skill's default ALWAYS reads 98%.

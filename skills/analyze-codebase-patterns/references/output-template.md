# Output Template

Exact structure for the output pattern catalog. Do not deviate.

## File header

```markdown
# Pattern Catalog: {project_name}

Generated: {ISO 8601 timestamp}
Codebase commit: {git SHA short}
Files analyzed: {N}
Files excluded: {M} ({reason})
Patterns canonized: {P}
Inconsistencies flagged: {I}
Critical gaps flagged: {C}
Categories covered: 6/6

## Summary

{2-3 sentence prose summary, 50-80 words. Lead with strongest finding.}

---
```

## Per-pattern entry

```markdown
### Pattern: {verb-noun name}

**Category**: {one of 6}
**Frequency**: {X} of {Y} applicable files ({Z}%)
**Confidence**: {high | medium | low}

**Description**:
{1-3 sentences plain language. What pattern does, when applies. No code in this field.}

**Canonical example**:
- Path: `{path}:{line}`
- Why this one: {1 sentence}

**Contrasting examples**:
1. `{path}:{line}` — {how it varies, 1 line}
2. `{path}:{line}` — {how it varies, 1 line}

**Anti-pattern (avoid)**:
{If found: `path:line` + 1-sentence why anti-pattern}
{If not found: "None found in current scope."}

**Migration note** (optional):
{Only if pattern in transition; e.g., "Migrating from legacy API to new API — completion: 67%"}

---
```

## Inconsistencies section

```markdown
## Inconsistencies (below threshold)

These constructs were observed but did NOT meet the canonization threshold. May indicate tech debt, in-progress migrations, or future canonization candidates.

### {Inconsistency name}

- **Suspected category**: {one of 6}
- **Frequency**: {X}/{Y} ({Z}%) — below {threshold}%
- **Files exhibiting**: list, capped at 5 ("... and N more")
- **Action recommended**: {investigate | migrate | accept legacy | refactor}

---
```

## Critical inconsistencies section (security/audit/data-integrity below 98%)

```markdown
## ⚠️ Critical: Security / Audit / Data-Integrity Gaps

The following constructs are EXPECTED in 98%+ of relevant files but were found below threshold. Each is a potential compliance or security gap.

### {Gap description}

- **Expected**: {what should be present}
- **Found in**: {X}/{Y} files ({Z}%)
- **Missing in**: {complete list — auditors need full list}
- **Severity**: {critical | high | medium}
- **Compliance domain**: {one of the project's `{compliance-profile}` domains — e.g., SOC2, ISO 27001, GDPR — or none}
- **Recommended action**: {immediate fix | sprint backlog | RFC | escalate}

---
```

## Category distribution

```markdown
## Category Distribution

| Category | Patterns Canonized | Files Covered | Coverage % |
|---|---|---|---|
| Architectural | {N} | {M} | {%} |
| Persistence | {N} | {M} | {%} |
| API Contracts | {N} | {M} | {%} |
| Cross-cutting | {N} | {M} | {%} |
| Security / Audit / Data-Integrity | {N} | {M} | {%} |
| {domain}-specific | {N} | {M} | {%} |
| **Total** | {sum} | {unique files} | — |
```

## Generation metadata

```markdown
## Generation Metadata

- Skill: analyze-codebase-patterns
- Skill version: {semver}
- Run by: {agent identifier}
- Run timestamp: {ISO 8601}
- Total wall time: {seconds}
- Self-validation: {PASSED | FAILED}
- Domain scope detected: {package list}
- Excludes applied: {glob list}
- Threshold overrides: {none | list with justifications}
```

## Formatting rules (must)

- ATX-style headers (`#`, `##`, `###`)
- Fenced code blocks with language tags only when showing actual code
- Path references in `inline code`
- No HTML tags in catalog
- No tables wider than 5 columns
- No code blocks longer than 30 lines (use path:line refs)

[REVIEW-8: Template assumes flat markdown. If the consuming project's wiki uses a different format (e.g., Confluence), add a transform step at consumption time. Keep generation format stable.]

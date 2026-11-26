# Output Template

Exact structure for the output glossary. Do NOT deviate.

## File header

```markdown
# Glossary: {project_name}

Generated: {ISO 8601 timestamp}
Codebase commit: {git SHA short}
Files analyzed: {N}
Terms canonized: {T}
Aliases mapped: {A}
Below-threshold candidates: {B}
Flagged for review: {F}
Domain categories covered: {C}/6

## Domain coverage

{1-2 sentence summary. Lead with strongest finding.}

## How to use this glossary

- Canonical entries alphabetically ordered within each category
- Aliases redirect to canonical via "See [Canonical Term]"
- Source references use `path:line` format relative to repo root
- Use as authoritative vocabulary for SDD specs, code reviews, AI agent prompts
- Re-generate after major refactors or domain expansions

---
```

## Per-term entry (canonical entries)

```markdown
### {Term Name}

**Category**: {Entity | Process | Status | Audit | Identity | Generic}
**Confidence**: {high | medium | low}
**Aliases**: {comma-separated list, or "None"}

**Definition**:
{1-3 sentences plain language. Domain-specific meaning. No code. Avoid circular definitions. Begin with expansion if abbreviation.}

**Domain context**:
{1-2 sentences explaining where/when term applies.}

**Examples in code**:
- `{path}:{line}` — {1-line note}
- `{path}:{line}` — {1-line note}
- `{path}:{line}` — {1-line note}

**Related terms**:
{Comma-separated cross-references: "[Identifier], [Approval], [Retention Window]". Must resolve to canonical entries.}

**Notes** (optional):
{Disambiguation hints, common confusions, deprecation status, regulatory considerations.}

---
```

## Aliases section

```markdown
## Aliases

- **Reference** → See [Identifier]
- **Code** → See [Identifier]
- **Draft Copy** → See [Record (legal)]
- **Ident.** → See [Identifier]

---
```

## Below-threshold terms section

```markdown
## Below threshold (not canonized)

Terms appeared but below threshold (3 distinct file refs, or 2 for hint-matched). Listed for traceability.

| Term | References | Reason for exclusion |
|---|---|---|
| {Term} | {N} | {below threshold | framework noise | unclear domain} |

---
```

## Flagged terms section

```markdown
## ⚠️ Flagged for human review

Terms with multiple meanings or unclear domain context. Resolve before next regeneration.

### {Term}

- **Observed meanings**:
  1. {meaning A}
  2. {meaning B}
- **Conflicting source references**:
  - `{path}:{line}` — meaning A
  - `{path}:{line}` — meaning B
- **Recommended action**: {split with scope qualifiers | pick canonical and list aliases | gather domain expert input | merge with existing entry}

---
```

## Category distribution

```markdown
## Category Distribution

| Category | Terms | % of total |
|---|---|---|
| Entity | {N} | {%} |
| Process | {N} | {%} |
| Status | {N} | {%} |
| Audit | {N} | {%} |
| Identity | {N} | {%} |
| Generic | {N} | {%} |
| **Total** | {sum} | 100% |

## Coverage check (when domain_hint declares core terms)

If a `domain_hint` declares core terms, verify each is present:

| Core term | Present? | Confidence | Aliases |
|---|---|---|---|
| {core term 1} | {YES/NO} | {h/m/l} | {list} |
| {core term 2} | {YES/NO} | {h/m/l} | {list} |
| {core term 3} | {YES/NO} | {h/m/l} | {list} |
| {core term 4} | {YES/NO} | {h/m/l} | {list} |
| {core term 5} | {YES/NO} | {h/m/l} | {list} |

If any absent: calibration warning logged in metadata.
```

## Generation metadata

```markdown
## Generation Metadata

- Skill: extract-domain-terms
- Skill version: {semver}
- Run by: {agent identifier}
- Run timestamp: {ISO 8601}
- Total wall time: {seconds}
- Self-validation: {PASSED | FAILED}
- Domain hint applied: {domain name | generic}
- Seed terms used: {none | comma-separated list}
- Excludes applied: {glob list}
- Threshold relaxed for hint-matched: {YES | NO}
- Calibration warnings: {none | list}
```

## Formatting rules

- ATX-style headers
- Term names in `### {Title Case}` heading
- Aliases in `**bold**` only in body text; cross-references in `[brackets]`
- Path references in `` `inline code` ``
- No HTML tags
- No tables wider than 4 columns
- No code blocks in definitions
- No markdown links — use `[Term Name]` notation

## Sort order

Within each category:
- Alphabetical by canonical name (case-insensitive)
- Acronyms sort by canonical form (e.g., an acronym like "SLA" sorts under "S")
- Multi-word terms sort by first word ("Grace Period" under "G")

## Output on success

```
Glossary written to {output_path} with {T} terms across {C} domain categories.
Self-validation: PASSED ({ISO 8601 timestamp})
```

Nothing else.

## Output on failure

```
Glossary NOT written. Self-validation: FAILED.
Failed checks:
  - {check description}
Recommendation: {1-line guidance}
```

Then exit non-zero.

[REVIEW-8: If the project's wiki uses a glossary macro or a non-markdown format, add a transform step at consumption time. Keep generation format as plain markdown.]

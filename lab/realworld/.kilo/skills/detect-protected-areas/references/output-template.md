# Output Template

Exact structure for the output catalog. Do NOT deviate.

## File header

```markdown
# Protected Areas Catalog: {project_name}

Generated: {ISO 8601 timestamp}
Codebase commit: {git SHA short}
Compliance profile: {soc2 | iso27001 | gdpr | generic}
Mode: {recall | strict}
Files analyzed: {N}
Areas flagged: {A}
Confidence distribution: {H high / M medium / L low}
Categories covered: {C}/6

## ⚠️ How to use this catalog

This catalog identifies code paths requiring elevated care during modification. Before proposing changes to any flagged file, consult the per-area entry for:
- Why the area is protected
- Which policies apply
- What approval is required for the action you intend

AI agents MUST consult this catalog before proposing changes. Silence on a specific action defaults to RESTRICTED, not ALLOWED.

## Coverage summary

{1-2 sentence overview. Lead with highest-density area.}

---
```

## Per-area entry

```markdown
### Area: `{relative/path/to/file.ext}`

**Category(ies)**: {Compliance & Audit, Security & Cryptography, ...}
**Confidence**: {high | medium | low}
**Reason this is protected**:
{1-2 sentences plain language explaining protection rationale.}

**Signals matched**:
- {Signal 1 — e.g., "Path matches `**/audit/**` (strong signal)"}
- {Signal 2 — e.g., "Imports a crypto cipher primitive (strong signal)"}
- {Signal 3 — e.g., "Method name `signToken` (medium signal)"}

**Action policy** (merged across categories):

| Action | Tier | Notes |
|---|---|---|
| Read | ALLOWED | — |
| Add tests | ALLOWED | — |
| Document | ALLOWED | — |
| Refactor (no behavior change) | RESTRICTED | Requires security reviewer |
| Modify audit semantics | FORBIDDEN | Compliance approval required |
| ... | ... | ... |

**Approval flow** (for RESTRICTED/FORBIDDEN):
{Brief description of who must approve and how.}

**Related areas**:
{Optional cross-reference to other entries with shared concerns.}

**Notes** (optional):
{Disambiguation hints, deprecation status, links to compliance docs.}

---
```

## Coverage gaps section

```markdown
## Coverage Gaps

Categories with zero or unexpectedly low coverage. May indicate:
- Codebase legitimately has no exposure in this category
- Signals not detecting present-but-unmarked areas (calibration gap)
- Compliance profile does not apply to this codebase

| Category | Areas Flagged | Expected (heuristic) | Status |
|---|---|---|---|
| Compliance & Audit | {N} | {expected} | {OK | INVESTIGATE} |
| Security & Cryptography | {N} | ... | ... |
| Business-Critical Logic | {N} | ... | ... |
| Data Integrity | {N} | ... | ... |
| Export Control & Regulatory | {N} | ... | ... |
| External Contract | {N} | ... | ... |

For INVESTIGATE row: manual review of relevant module; adjust `custom_signal_file`; re-run with `mode = recall` if currently strict.

---
```

## Override registry

```markdown
## Override Registry

Approved overrides where FORBIDDEN action was permitted with formal sign-off.

| Date | File | Action | Approver | Justification | Expires |
|---|---|---|---|---|---|
| {YYYY-MM-DD} | `{path}` | {action} | {identity/role} | {ticket/memo} | {YYYY-MM-DD or "permanent"} |

If empty: "No active overrides."

---
```

## Critical inconsistencies section

```markdown
## ⚠️ Critical Inconsistencies

Findings indicating gaps that should be addressed BEFORE relying on this catalog for governance:

- {Description, e.g., "Audit-log write path detected in 3 files but @AuditRequired annotation only on 1. Recommend annotating all 3."}

If empty: "No critical inconsistencies found."

---
```

## Category distribution

```markdown
## Category Distribution

| Category | Areas | % of total |
|---|---|---|
| Compliance & Audit | {N} | {%} |
| Security & Cryptography | {N} | {%} |
| Business-Critical Logic | {N} | {%} |
| Data Integrity | {N} | {%} |
| Export Control & Regulatory | {N} | {%} |
| External Contract | {N} | {%} |

(Areas in multiple categories counted in each. Total may exceed area count.)
```

## Generation metadata

```markdown
## Generation Metadata

- Skill: detect-protected-areas
- Skill version: {semver}
- Run by: {agent identifier}
- Run timestamp: {ISO 8601}
- Total wall time: {seconds}
- Self-validation: {PASSED | FAILED}
- Compliance profile: {profile name}
- Mode: {recall | strict}
- Custom signal file: {path or "none"}
- Excludes applied: {glob list}
- Mandatory areas verified: {YES | NO — list missing if NO}
```

## Formatting rules

- ATX-style headers
- Path references in `inline code`
- Action policies as tables (clarity over prose)
- Signal matches as bulleted lists
- No HTML tags
- No code excerpts in catalog (reference by path:line only — protecting sensitive content)
- No tables wider than 5 columns

## Sort order

- Group by primary category (first listed for each area)
- Within category, sort by confidence (high → medium → low)
- Within same confidence, sort alphabetically by file path

Categories ordered: Compliance & Audit, Security & Cryptography, Business-Critical, Data Integrity, Export Control, External Contract.

## Output on success

```
Protected-areas catalog written to {output_path} with {A} areas across {C} categories.
Self-validation: PASSED ({ISO 8601 timestamp})
```

## Output on failure

```
Protected-areas catalog NOT written. Self-validation: FAILED.
Failed checks:
  - {check description}
Recommendation: {1-line guidance}
```

Then exit non-zero. NEVER write partial catalog. Cost of incomplete catalog is HIGH because consumers assume completeness.

[REVIEW-11: If your org has a parallel governance system (CODEOWNERS, internal change-management tool), this catalog should be exported/synced. Add a transform step at consumption time.]

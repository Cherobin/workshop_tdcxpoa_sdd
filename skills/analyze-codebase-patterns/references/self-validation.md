# Self-Validation Checklist

Before writing the output catalog, run this checklist. If ANY item fails, fix and re-run, NOT write the broken output.

## Structural validation

- [ ] Every pattern entry has all required fields (Category, Frequency, Confidence, Description, Canonical example, Contrasting examples, Anti-pattern)
- [ ] Every pattern's Category is one of 6 canonical categories
- [ ] Every Frequency shows numerator AND denominator
- [ ] Every Canonical example references existing path:line in analyzed codebase
- [ ] Header block populated with all metadata fields

## Threshold validation

- [ ] No security/audit/data-integrity pattern below 98% — below 98% MUST move to "Critical Inconsistencies"
- [ ] No architectural pattern below 70%
- [ ] No persistence pattern below 85%
- [ ] No API pattern below 80%
- [ ] No cross-cutting pattern below 65%
- [ ] No {domain}-specific pattern canonized outside `domain_scope`
- [ ] No threshold silently lowered — overrides justified in metadata

## Content validation

- [ ] No code example exceeds 30 lines
- [ ] Every "Anti-pattern" field filled (finding or "None found in current scope")
- [ ] Inconsistencies section present (even if empty: "No inconsistencies found")
- [ ] Critical Inconsistencies section present (even if empty: "No critical gaps found")
- [ ] Category distribution table sums correctly
- [ ] Summary paragraph 50-80 words

## Anti-duplication validation

- [ ] No two patterns have same name
- [ ] No two patterns describe same construct under different names
- [ ] No pattern overlaps with entry in Inconsistencies section

## Cross-reference validation

- [ ] Every Canonical example path:line verified to exist
- [ ] Every Contrasting example path:line verified
- [ ] Every Anti-pattern path:line reference verified
- [ ] All path references use forward slashes

## Compliance validation

- [ ] No file path references directory marked sensitive by `detect-protected-areas` (or note gap in metadata)
- [ ] Output does NOT include actual source code from sensitive areas — only references
- [ ] Audit trail captured in metadata
- [ ] If {domain}-specific patterns present, metadata flags export-control review recommendation

## Honesty validation

- [ ] Confidence ratings reflect sample sizes (high ≥50; medium 10-49; low <10)
- [ ] Patterns from cohorts < 10 files explicitly labeled "low confidence"
- [ ] Generated code excluded from analysis
- [ ] Test code excluded (unless explicitly requested)
- [ ] No patterns with placeholder values like "TBD", "N/A", "{...}"

## Calibration validation

- [ ] Total uncategorized files ≤ 10% of analyzed total — if exceeds, do NOT write output, recommend taxonomy revision
- [ ] Each category has at least 1 pattern OR explicit note "No canonized patterns in this category"
- [ ] Cross-cutting category does not contain stylistic noise

## If any check fails

1. Do NOT write to `output_path`
2. Log specific failed check(s) and offending item(s)
3. Attempt repair if structural (fill missing field with explicit "Not analyzed: <reason>")
4. If threshold check fails: re-categorize OR move to inconsistencies. Do NOT lower threshold.
5. Re-run validation
6. Only write when ALL pass

If after 3 repair attempts validation still fails, abort and produce structured error report. Error goes to stderr/log, NOT to `output_path`.

## Output on success

```
Pattern catalog written to {output_path} with {N} patterns across 6 categories.
Self-validation: PASSED ({ISO 8601 timestamp})
```

Nothing else.

## Output on failure

```
Pattern catalog NOT written. Self-validation: FAILED.
Failed checks:
  - {check description 1}
  - {check description 2}
Recommendation: {1-line guidance}
```

Then exit non-zero.

[REVIEW-11: Add project-specific compliance checks after first run reveals what auditors actually inspect. Current checks are framework-level, not project-specific.]

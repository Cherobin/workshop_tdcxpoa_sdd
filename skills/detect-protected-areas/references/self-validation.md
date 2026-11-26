# Self-Validation Checklist: detect-protected-areas

Run ALL checks before writing `protected-areas.md`. If ANY fails, fix and re-run.

## Section 1: Completeness

- [ ] Every protected area has: path, category(ies), confidence, signals matched, action policy
- [ ] Every category from canonical 6-category list
- [ ] Every action policy from 4-tier list (ALLOWED / ALLOWED-WITH-REVIEW / RESTRICTED / FORBIDDEN)
- [ ] Multi-category areas show MERGED policy (most restrictive wins)
- [ ] No area has policy "ALLOWED for everything" — protected means at least one restriction

## Section 2: Mandatory Coverage

- [ ] Areas in `crypto/`, `security/`, `audit/` packages ALL flagged (non-negotiable defaults)
- [ ] If the `compliance_profile` mandates them: secret/credential handling, signature verification, audit-log writes ALL flagged
- [ ] Catalog includes "Coverage Gaps" section listing categories with zero areas

## Section 3: Confidence Ratings

- [ ] Confidence ratings reflect signal counts (high ≥3 signals; medium 2; low 1)
- [ ] Every area cites specific signals matched (not "feels sensitive")

## Section 4: Path Validation

- [ ] Source paths verified to exist in current commit
- [ ] Generated code excluded
- [ ] Test code scanned (security tests are protected too)

## Section 5: Content Safety

- [ ] No actual sensitive content (keys, secrets, PII) in catalog
- [ ] References by path:line only

## Section 6: Sanity Checks

- [ ] If recall mode flags > 30% of files: warn (codebase unusually compliance-heavy OR signals too liberal)
- [ ] If strict mode flags < 5% of files in a high-rigor compliance profile: warn (signals too tight)

---

**Cost of incomplete catalog is HIGH**. Do not skip validation.

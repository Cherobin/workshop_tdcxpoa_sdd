# Action Policies

What AI agents and contributors are allowed, restricted, or forbidden in protected areas. Per-category; multi-category areas inherit strictest policy.

## Action tiers (4 tiers)

**ALLOWED** (no special process required):
- Read the code
- Add unit/integration tests
- Document existing behavior
- Add structured logging that doesn't change behavior
- Run static analysis and report findings

**ALLOWED-WITH-REVIEW** (additive changes that need awareness but not full approval flow):
- Add new migration files (new files only, never modify existing)
- Add new endpoint version
- Add new tests that exercise new edge cases

Approval flow: regular PR review with awareness flag, not formal compliance/security review.

**RESTRICTED** (require explicit human approval before change):
- Refactor / rename / extract methods
- Modify error handling or logging behavior
- Change dependencies (upgrade, swap, remove)
- Modify configuration values affecting protected behavior
- Reformat in ways that obscure history (large diffs)

**FORBIDDEN** (default-deny; require formal change-control process to override):
- Delete protected files or methods
- Weaken security primitives (downgrade hash, change cipher mode, shorten keys)
- Modify audit-log write paths (append-only invariants)
- Modify signature verification or credential/token validation
- Bypass authentication/authorization checks
- Change cryptographic constants (salts, iteration counts, IVs)
- Modify regulated/export-controlled logic without compliance review

## Per-category policy matrix

### Category 1: Compliance & Audit

| Action | Tier |
|---|---|
| Read | ALLOWED |
| Add tests | ALLOWED |
| Document | ALLOWED |
| Add logging (non-audit) | ALLOWED |
| Refactor (preserve audit semantics) | RESTRICTED |
| Modify audit log schema | FORBIDDEN |
| Change retention policy | FORBIDDEN |
| Bypass audit emission | FORBIDDEN |
| Delete audit code | FORBIDDEN |
| Modify append-only invariants | FORBIDDEN |

**Approval RESTRICTED**: compliance reviewer in PR. Document why audit semantics preserved.
**Override FORBIDDEN**: written compliance/legal approval, captured in PR description with reviewer identity.

### Category 2: Security & Cryptography

| Action | Tier |
|---|---|
| Read | ALLOWED |
| Add tests (including negative) | ALLOWED |
| Document | ALLOWED |
| Add observability (counters, metrics) | ALLOWED |
| Refactor (no behavior change) | RESTRICTED |
| Upgrade crypto library | RESTRICTED |
| Change error messages (avoid info leak) | RESTRICTED |
| Downgrade primitives (e.g., SHA-256 → SHA-1) | FORBIDDEN |
| Change cipher mode | FORBIDDEN |
| Modify key derivation parameters | FORBIDDEN |
| Disable security checks | FORBIDDEN |
| Hardcode secrets | FORBIDDEN |
| Bypass auth/authz | FORBIDDEN |

**Approval RESTRICTED**: security reviewer in PR. Crypto-library upgrades require deprecation-period plan.
**Override FORBIDDEN**: CISO-equivalent approval and explicit rationale. Override logged in catalog metadata for next regeneration to track.

### Category 3: Business-Critical Logic

| Action | Tier |
|---|---|
| Read | ALLOWED |
| Add tests | ALLOWED |
| Document | ALLOWED |
| Add observability | ALLOWED |
| Modify pricing logic | RESTRICTED |
| Modify access/eligibility enforcement | RESTRICTED |
| Add feature flag wrap | RESTRICTED |
| Refactor with behavior preservation | RESTRICTED |
| Bypass access/eligibility check | FORBIDDEN |
| Hardcode access decisions | FORBIDDEN |
| Disable enforcement in non-test code | FORBIDDEN |

**Approval RESTRICTED**: product owner + finance approval for pricing changes; product owner for access/eligibility changes.

### Category 4: Data Integrity

| Action | Tier |
|---|---|
| Read | ALLOWED |
| Add tests with isolated DB | ALLOWED |
| Document | ALLOWED |
| Add new migration (additive) | ALLOWED-WITH-REVIEW |
| Add idempotency to existing logic | RESTRICTED |
| Modify existing migration | FORBIDDEN |
| Modify money arithmetic | RESTRICTED |
| Change transactional boundaries | RESTRICTED |
| Backfill production data | FORBIDDEN-without-runbook |
| Drop tables/columns | FORBIDDEN |

**Note "Modify existing migration"**: Once migration has run in any non-dev environment, it is immutable. New migrations replace; old ones stay. Hard invariant.

### Category 5: Export Control & Regulatory

| Action | Tier |
|---|---|
| Read | ALLOWED |
| Add tests | ALLOWED |
| Document | ALLOWED |
| Refactor with behavior preservation | RESTRICTED |
| Add new region/country support | RESTRICTED |
| Remove region restriction | FORBIDDEN |
| Bypass region check | FORBIDDEN |
| Weaken cryptographic strength config | FORBIDDEN |
| Modify sanctioned-entity logic | FORBIDDEN |

**Override FORBIDDEN**: legal/compliance approval, captured with regulatory citation.

[REVIEW-9: Your org may have specific export-control review processes (e.g., a trade-compliance team). Document the actual approval path after first run.]

### Category 6: External Contract

| Action | Tier |
|---|---|
| Read | ALLOWED |
| Add tests | ALLOWED |
| Document | ALLOWED |
| Add new endpoint version | ALLOWED-WITH-REVIEW |
| Modify existing endpoint (additive) | RESTRICTED |
| Change response schema (additive only) | RESTRICTED |
| Remove endpoint | FORBIDDEN |
| Change response schema (breaking) | FORBIDDEN |
| Change webhook payload format | FORBIDDEN |
| Change event schema for emitted events | FORBIDDEN |

**Note**: External contracts are versioned. Breaking changes require new version, not modification. Old version remains until partners migrate.

## Policy merging for multi-category areas

When area falls in multiple categories, action policy is **strictest** per action across categories.

**Worked example**: Category 2 (Security) + Category 3 (Business-Critical) — credential/token validator.

- Cat 2 "Refactor (no behavior change)" = RESTRICTED
- Cat 3 "Refactor with behavior preservation" = RESTRICTED
- Merged: RESTRICTED

- Cat 2 "Modify error messages" = RESTRICTED
- Cat 3 (no specific entry; defaults ALLOWED for read-style)
- Merged: RESTRICTED (Cat 2 wins)

- Cat 2 "Downgrade primitives" = FORBIDDEN
- Cat 3 no equivalent
- Merged: FORBIDDEN (only one category needs to forbid for merge to forbid)

**Tier precedence (most restrictive first)**:
FORBIDDEN > RESTRICTED > ALLOWED-WITH-REVIEW > ALLOWED

Any tier above ALLOWED in any one category propagates to merged policy.

## How AI agents read this catalog

Before proposing change:

1. Resolve file path to catalog entry (if any)
2. Identify action category for proposed change (refactor, modify, delete, etc.)
3. Look up merged policy for that action
4. If ALLOWED → proceed
5. If ALLOWED-WITH-REVIEW → propose with awareness flag in PR
6. If RESTRICTED → propose with explicit justification, request human review, do NOT auto-merge
7. If FORBIDDEN → refuse change. Surface reason and approval flow.

When catalog is silent on specific action for a category, default to RESTRICTED. Silence is not permission.

## Override registry

Approved overrides (FORBIDDEN action permitted with formal sign-off) logged in catalog metadata under "Override Registry":

- Date
- File and action overridden
- Approver identity
- Justification reference (ticket, document, compliance memo)
- Expiration (if temporary)

Registry consulted on next catalog regeneration so one-off approvals do not silently drop.

[REVIEW-10: Override registry is an important governance mechanism. Confirm with your internal audit/governance function that the proposed format is sufficient, or align to existing override-tracking systems.]

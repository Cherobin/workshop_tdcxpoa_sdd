---
description: Detect and auto-update stale SDD artifacts (constitution, glossary, pattern-catalog, protected-areas, and the dependencies.yaml registry) after spec implementation. Ensures documentation and the project registry stay synchronized with code reality.
---

# Workflow: /validate-artifact-staleness

Validate that SDD artifacts remain current after spec implementation. Detects drift between code reality and documentation, then auto-updates artifacts with appropriate checkpoint discipline.

## Why this workflow matters

SDD artifacts are authoritative only if they reflect reality. After implementation:
- Dependencies added/removed/upgraded or projects/contracts changed without updating `dependencies.yaml`
- New domain terms may have been introduced without glossary updates
- Novel patterns may have emerged without catalog documentation
- Security-sensitive code may have been added without protected-area registration
- Spec deviations may warrant formal constitution amendments

Without validation, artifacts drift and lose authority. This workflow closes the feedback loop.

## When to run

- After spec implementation is complete (pre-merge, as part of MR validation)
- As a companion to `/validate-implementation`
- Before approving any MR that implements a spec
- When artifacts feel "stale" relative to recent implementations

## When NOT to run

- Implementation not yet complete — wait until code is ready for review
- No spec exists — artifacts were not the basis for implementation
- Trivial change (typo, formatting) — artifact staleness unlikely
- Artifacts were just bootstrapped — no implementation to compare against

## Prerequisites

- Spec exists at `docs/sdd/specs/{feature-id}/spec.md`
- Implementation diff available (changed files from MR/commit)
- SDD artifacts exist:
  - `docs/sdd/constitution.md`
  - `docs/sdd/glossary.md`
  - `docs/sdd/pattern-catalog.md`
  - `docs/sdd/protected-areas.md`

If any artifact is missing, run `/bootstrap-brownfield` first.

## Input

User provides:
- **Feature ID**: identifies the spec (e.g., PROJ-123)
- **Implementation path**: path to implemented code or MR diff
- Optionally: specific artifacts to check (default: all four)

## Steps

### Step 1: Load context

Read the following files:

1. `docs/sdd/specs/{feature-id}/spec.md` — the implemented spec
2. `docs/sdd/constitution.md` — current binding principles
3. `docs/sdd/glossary.md` — current canonical vocabulary
4. `docs/sdd/pattern-catalog.md` — current code patterns
5. `docs/sdd/protected-areas.md` — current sensitive paths

Extract from spec:
- **Divergences with Ticket** section — explicit deviations
- **Deliverables** section — files created/modified
- **Compliance Notes** — principles and terms referenced
- **Pattern References** — patterns followed or deviated from

Do NOT proceed until all artifacts are loaded.

### Step 2: Collect implementation diff

Identify all files changed in the implementation:

```
Changed files:
- src/.../NewService.ext (ADDED)
- src/.../ExistingEntity.ext (MODIFIED)
- config/application.properties (MODIFIED)
```

For each file, note:
- File path and change type (ADDED/MODIFIED/REMOVED)
- Key identifiers (class names, method names, annotations)
- Domain terms used in code (class names, variables, comments)

### Step 3: Detect glossary staleness

**Goal**: Identify domain terms in implementation not present in glossary.

**Process**:

1. Extract candidate terms from implementation:
   - Class names (PascalCase → split into words)
   - Method names with domain significance
   - Constants and enum values
   - Comments with domain language
   - Spec deliverables naming

2. Cross-reference with `glossary.md`:
   - Term present → no action
   - Term absent but synonym exists → flag for alias addition
   - Term absent, no synonym → flag for new entry

3. Filter noise:
   - Exclude generic programming terms (Service, Controller, Repository)
   - Exclude framework terms (framework, ORM, and boilerplate libraries)
   - Focus on domain-specific vocabulary

**Output**:
```markdown
### Glossary Staleness

| Term | Status | Proposed Action |
|------|--------|-----------------|
| ExampleEntity | MISSING | Add definition: "Entity representing..." |
| ExampleStatus | MISSING | Add definition: "Enum for example states" |
| CanonicalTerm | EXISTS | No action |
```

### Step 4: Detect pattern catalog staleness

**Goal**: Identify novel patterns in implementation not documented in catalog.

**Process**:

1. Analyze implementation structure:
   - New architectural patterns (layering, composition)
   - New persistence patterns (annotations, mappings)
   - New API contract patterns (DTO structures, response formats)
   - New cross-cutting patterns (logging, exception handling)
   - New security patterns (auth, credential handling)

2. Compare with `pattern-catalog.md`:
   - Pattern exists with matching frequency → no action
   - Pattern exists but frequency changed → flag for update
   - Novel pattern not in catalog → flag for addition

3. Evaluate reusability:
   - One-off implementation → do not add to catalog
   - Reusable across features → add to catalog
   - Threshold: pattern should apply to 2+ use cases

**Output**:
```markdown
### Pattern Catalog Staleness

| Pattern | Status | Reusable? | Proposed Action |
|---------|--------|-----------|-----------------|
| Canonical persistence wiring | MISSING | Yes (3+ entities) | Add to Category 2: Persistence |
| Custom retry logic | MISSING | No (one-off) | No action |
| DTO validation pattern | EXISTS | — | Update frequency: 87% → 90% |
```

### Step 5: Detect protected areas staleness

**Goal**: Identify security/compliance-sensitive code not registered as protected.

**Process**:

1. Scan implementation for protection markers:
   - Authorization annotations or guards (framework-specific)
   - Auth/credential handling: token services, secret references
   - Audit logging: audit annotations, audit field patterns
   - Data integrity: entity listeners, validation constraints
   - External contracts: API clients, gateway integrations

2. Cross-reference with `protected-areas.md`:
   - Path already protected → no action
   - Path matches existing category → verify action policies apply
   - New sensitive path → flag for registration

3. Classify sensitivity:
   - **High**: auth, credentials, audit core
   - **Medium**: validation, entity mappings, API contracts
   - **Low**: logging configuration, utility security

**Output**:
```markdown
### Protected Areas Staleness

| Path | Sensitivity | Category | Proposed Action |
|------|-------------|----------|-----------------|
| NewAuthClient.ext | High | Security & Cryptography | Register with RESTRICTED policy |
| AuditFieldMapper.ext | High | Compliance & Audit | Register with RESTRICTED policy |
| ValidationService.ext | Medium | Data Integrity | Register with ALLOWED-WITH-REVIEW |
```

### Step 6: Detect constitution staleness

**Goal**: Identify spec deviations or new rules requiring constitution amendment.

**Process**:

1. Parse spec "Divergences" section:
   - Explicit deviations from constitution principles
   - Justified pattern violations
   - New compliance requirements discovered

2. Analyze implementation against constitution:
   - Does implementation follow binding principles?
   - Does implementation reject any anti-principles?
   - Does implementation introduce new non-negotiables?

3. Check for amendment triggers:
   - Deviation justified and should become policy → propose principle amendment
   - New compliance requirement → propose new binding principle
   - Technical bias shift → propose technical bias update

**Output**:
```markdown
### Constitution Staleness

| Trigger | Type | Proposed Amendment |
|---------|------|-------------------|
| Spec justified persistence-pattern deviation | PRINCIPLE_AMENDMENT | Add Principle 11: "Canonical persistence pattern for critical entities" |
| New {compliance-profile} requirement discovered | NEW_PRINCIPLE | Add Principle 12: "Data subject rights must be auditable" |
| No divergences | — | No action |
```

### Step 6.5: Detect dependency-registry staleness

**Goal**: Identify drift between `dependencies.yaml` and reality (the workspace + build manifests).

**Process**:

1. **Project drift** — compare registered projects vs the workspace:
   - A project directory exists (has a build manifest) but is missing from `dependencies.yaml` → **ADD**
   - A registered project's path no longer resolves → **REMOVE / flag**
2. **Tech-stack / dependency drift** — for the implemented change, compare the project's build
   manifest/lockfile against its registry entry:
   - `tech_stack` changed (new runtime/framework/datastore) not reflected → **UPDATE**
   - A dependency added/removed/upgraded that changes the project's declared stack → **UPDATE**
3. **Contract drift** — did the change alter an exposed contract (endpoint/event/library API)
   listed under `contracts_exposed` / `contracts`?
   - New/changed contract not in the registry → **UPDATE**
   - **Breaking** change to a contract with `consumed_by` entries → flag consumers for notice

**Update policy**:
- Project add / tech-stack update → **ALLOWED-WITH-REVIEW** (auto-update after confirmation)
- Project remove, or a **breaking** contract change with consumers → **RESTRICTED**
  (surface the affected `consumed_by` teams; do not silently rewrite the registry)

**Output**:
```markdown
### Dependency Registry Staleness

| Item | Type | Change | Proposed Action |
|------|------|--------|-----------------|
| service-x | PROJECT_ADD | new project with a build manifest, not registered | Add to dependencies.yaml (ALLOWED-WITH-REVIEW) |
| service-core.tech_stack | UPDATE | datastore added in manifest | Update entry (ALLOWED-WITH-REVIEW) |
| /api/core/* (v2) | CONTRACT_BREAKING | response schema changed; consumed_by: orchestrator | RESTRICTED — notify orchestrator team |
| (none) | — | registry matches reality | No action |
```

### Step 7: Apply auto-updates with checkpoints

For each staleness finding, apply the appropriate update policy:

#### 7.1 Glossary updates (ALLOWED)

```
Policy: ALLOWED — auto-update with notice
Checkpoint: Soft (proceed with notification)
```

**Process**:
1. Generate glossary entry for each new term
2. Append to appropriate category in `glossary.md`
3. Update term count in header
4. Surface notification: "Glossary updated: +N terms"

**No blocking checkpoint** — glossary additions are low-risk.

#### 7.2 Pattern catalog updates (ALLOWED-WITH-REVIEW)

```
Policy: ALLOWED-WITH-REVIEW — update after confirmation
Checkpoint: Confirm reusability before adding
```

**Process**:
1. For each novel pattern flagged as reusable:
   - Surface: "Pattern `X` identified. Confirm reusability? [Y/N]"
   - If confirmed: add to appropriate category
   - If rejected: skip (one-off implementation)
2. For frequency updates: auto-apply (no confirmation needed)
3. Update pattern count in header

**CHECKPOINT**: Pause for reusability confirmation.

#### 7.3 Protected areas updates (RESTRICTED)

```
Policy: RESTRICTED — requires security reviewer approval
Checkpoint: Mandatory — block until approved
```

**Process**:
1. For each new protected path:
   - Surface: "New protected area detected: `path`. Requires security reviewer."
   - Generate proposed entry with action policies
   - **DO NOT auto-update** — wait for approval
2. If approved: append to `protected-areas.md`
3. If rejected: document reason in staleness report

**CHECKPOINT**: Mandatory pause. Surface:
```
CHECKPOINT — Protected Areas Update

New paths detected:
- NewAuthClient.ext (Security & Cryptography)
- AuditFieldMapper.ext (Compliance & Audit)

Policy tier: RESTRICTED
Approval required: Security reviewer

Decision needed: Approve registration with proposed action policies?
Default if dismissed: Do not proceed.
```

#### 7.4 Constitution updates (RESTRICTED)

```
Policy: RESTRICTED — requires tech lead + compliance approval
Checkpoint: Mandatory — block until approved
```

**Process**:
1. For each proposed amendment:
   - Surface: "Constitution amendment proposed. Requires tech lead + compliance."
   - Generate proposed amendment text
   - **DO NOT auto-update** — wait for approval
2. If approved: apply amendment to `constitution.md`
3. If rejected: document in staleness report; spec deviation remains one-off

**CHECKPOINT**: Mandatory pause. Surface:
```
CHECKPOINT — Constitution Amendment

Proposed amendment:
- Principle 11: "Canonical persistence pattern required for entities with audit trail"
- Rationale: PROJ-123 justified deviation; applies to 3+ entities

Policy tier: RESTRICTED
Approval required: Tech lead + compliance reviewer

Decision needed: Approve amendment to constitution?
Default if dismissed: Do not proceed. Deviation remains spec-local.
```

### Step 8: Generate staleness report

Produce `artifact-staleness-report-{feature-id}.md`:

```markdown
# Artifact Staleness Report

**Feature ID**: {feature-id}
**Spec**: docs/sdd/specs/{feature-id}/spec.md
**Validated**: {ISO 8601 timestamp}
**Validator**: AI agent

---

## Executive Summary

| Artifact | Staleness Detected | Action Taken | Status |
|----------|-------------------|--------------|--------|
| Glossary | +3 terms | Auto-updated | ✓ COMPLETE |
| Pattern Catalog | +1 pattern | Awaiting confirmation | ⏳ PENDING |
| Protected Areas | +2 paths | Awaiting approval | 🔒 BLOCKED |
| Constitution | +1 amendment | Awaiting approval | 🔒 BLOCKED |

**Overall**: 1 complete, 1 pending, 2 blocked

---

## Glossary Updates

**Status**: ✓ AUTO-UPDATED

| Term | Category | Definition |
|------|----------|------------|
| ExampleEntity | {domain} | Entity representing an example domain object's configuration |
| ExampleStatus | {domain} | Enum indicating example state (PENDING, COMPLETE, FAILED) |
| ExampleResolution | {domain} | Process of mapping input codes to domain objects |

**Glossary.md**: Updated (+3 terms, new total: 25)

---

## Pattern Catalog Updates

**Status**: ⏳ AWAITING CONFIRMATION

| Pattern | Category | Frequency | Reusable? |
|---------|----------|-----------|-----------|
| Canonical Persistence Entity Wiring | Persistence | 3/8 entities (37.5%) | CONFIRM? |

**Action required**: Confirm pattern is reusable (not one-off).

---

## Protected Areas Updates

**Status**: 🔒 BLOCKED — Requires security reviewer

| Path | Sensitivity | Category | Proposed Policy |
|------|-------------|----------|-----------------|
| ExampleEntityService.ext | Medium | Data Integrity | ALLOWED-WITH-REVIEW |

**Action required**: Security reviewer approval for protected area registration.

---

## Constitution Updates

**Status**: 🔒 BLOCKED — Requires tech lead + compliance

| Amendment | Type | Rationale |
|-----------|------|-----------|
| Principle 11: Canonical persistence wiring for critical entities | NEW_PRINCIPLE | Justified deviation in PROJ-123 applies broadly |

**Action required**: Tech lead + compliance approval for constitution amendment.

---

## Approval Checklist

- [x] Glossary: Auto-updated (no approval needed)
- [ ] Pattern Catalog: Confirm reusability
- [ ] Protected Areas: Security reviewer approval
- [ ] Constitution: Tech lead + compliance approval

---

## Next Steps

1. Review this report
2. Provide confirmations/approvals for pending items
3. Re-run `/validate-artifact-staleness` to apply approved updates
4. Proceed to MR merge once all artifacts synchronized
```

### Step 9: Surface checkpoint

Present summary to user:

```
═══════════════════════════════════════════════════════
ARTIFACT STALENESS VALIDATION COMPLETE
═══════════════════════════════════════════════════════

Feature: {feature-id}
Spec: docs/sdd/specs/{feature-id}/spec.md

Glossary:        +3 terms     ✓ AUTO-UPDATED
Pattern Catalog: +1 pattern   ⏳ AWAITING CONFIRMATION
Protected Areas: +2 paths     🔒 BLOCKED (security reviewer)
Constitution:    +1 amendment 🔒 BLOCKED (tech lead + compliance)

Report: artifact-staleness-report-{feature-id}.md

Blocking items: 2
Action needed: Provide approvals, then re-run to apply.

═══════════════════════════════════════════════════════
```

WAIT for user to address pending items.

## Rules

<rules>
  <rule severity="block">
    NEVER auto-update constitution.md without explicit tech lead + compliance approval. Constitution changes affect all future implementations.
  </rule>
  <rule severity="block">
    NEVER auto-update protected-areas.md without security reviewer approval. Incorrect protection policies create compliance risk.
  </rule>
  <rule severity="block">
    NEVER add one-off patterns to pattern-catalog.md. Patterns must be reusable (2+ use cases) to avoid catalog bloat.
  </rule>
  <rule severity="warn">
    If glossary update introduces term conflicting with existing synonym, flag for manual resolution before auto-updating.
  </rule>
  <rule severity="warn">
    If pattern frequency update changes threshold tier (e.g., 97% → 99%), surface for review — threshold changes affect validation strictness.
  </rule>
  <rule severity="warn">
    If no staleness detected in any artifact, explicitly state "No staleness detected — artifacts current" rather than silent success.
  </rule>
</rules>

## Integration with other workflows

| Workflow | Integration Point |
|----------|-------------------|
| `/validate-implementation` | Run `/validate-artifact-staleness` before or after implementation validation |
| `/roadmap-implement` | Add staleness check at end of implementation phase |
| `/bootstrap-brownfield` | Staleness validation assumes bootstrap complete; if artifacts missing, run bootstrap first |
| `/spec-delta-markers` | Delta markers inform which artifacts might be affected |

## Recommended workflow sequence

```
1. /roadmap-create-spec     → spec.md
2. /spec-delta-markers      → validate delta scope
3. /validate-spec-size      → validate spec sizing
4. /roadmap-plan            → plan.md
5. /roadmap-tasks           → tasks.md
6. /roadmap-implement       → code changes
7. /validate-artifact-staleness  ← THIS WORKFLOW
8. /validate-implementation → final validation
9. MR merge
```

## Anti-patterns to avoid

- **Staleness debt**: Skipping this workflow accumulates artifact drift. Run after every implementation.
- **Over-registration**: Adding every new file to protected-areas. Only security/compliance-sensitive paths belong.
- **Glossary pollution**: Adding every class name to glossary. Only domain-significant terms belong.
- **Premature amendment**: Proposing constitution changes for one-off deviations. Amendments should reflect policy shifts.
- **Checkpoint fatigue**: Blocking on everything. ALLOWED updates should auto-apply; only RESTRICTED items block.

## Output

- `artifact-staleness-report-{feature-id}.md` — full staleness report
- Updated `glossary.md` (if terms detected and no conflicts)
- Console summary with action items

## Theoretical grounding

- **SDD feedback loop**: Artifacts are authoritative only if synchronized with implementation reality
- **Checkpoint discipline**: RESTRICTED actions require explicit approval (per `sdd-principles.md`)
- **Brownfield-first**: Existing artifacts evolved from code; staleness validation continues this evolution

[REVIEW-1: Glossary term extraction heuristics may produce false positives. Consider NLP-based domain term detection for higher precision.]

[REVIEW-2: Pattern reusability threshold (2+ use cases) is heuristic. May need calibration per project size.]

[REVIEW-3: Constitution amendment frequency should be low. If this workflow proposes amendments frequently, spec deviations may be over-justified.]

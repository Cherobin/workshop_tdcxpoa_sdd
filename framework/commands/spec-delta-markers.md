---
description: Enforce brownfield-first delta markers (ADDED/MODIFIED/REMOVED) in specs. Validates each delta type against constitution and protected-areas. Keeps specs minimal by focusing only on what changes.
---

# Workflow: /spec-delta-markers

Apply **brownfield-first delta markers** to a spec or change proposal. This workflow ensures specs describe ONLY what changes — not the entire system — making SDD viable on legacy codebases.

## Why delta markers matter

Traditional SDD frameworks assume greenfield projects. On brownfield (legacy) codebases, they fail because:

- First spec for a small feature would require describing 300+ endpoints
- All implicit business rules would need documentation
- All contracts with other systems would need mapping

**Delta markers solve this**: describe only what changes.

| Marker | Meaning | Example |
|--------|---------|---------|
| **ADDED** | New functionality | New field on endpoint, new validation rule |
| **MODIFIED** | Existing behavior altered | Validation X now applies to field Y |
| **REMOVED** | Functionality removed or deprecated | Endpoint V deprecated |

Each spec focuses on the delta, not the state.

## When to run

- After `/roadmap-create-spec` produces a draft spec
- When reviewing a spec that seems too large or describes existing behavior
- When validating that a change proposal is properly scoped
- Before `/roadmap-plan` to ensure plan only covers deltas

## When NOT to run

- Greenfield project with no existing code → delta markers not applicable
- Spec already uses delta markers and has been validated
- Trivial change (typo, formatting) → delta markers overkill

## Prerequisites

- `docs/sdd/constitution.md` exists
- `docs/sdd/protected-areas.md` exists
- Spec or change proposal exists (file path or inline description)

## Input

User provides:
- **Spec path**: Path to existing spec.md, OR
- **Change description**: Inline description of proposed changes

## Steps

### Step 1: Load validation context

Read:
- `docs/sdd/constitution.md`
- `docs/sdd/protected-areas.md`
- `docs/sdd/glossary.md` (if exists)

Extract:
- Constitution non-negotiables
- Protected area paths and their action policies
- Canonical terms

### Step 2: Parse proposed changes

From the spec or description, extract each discrete change:

```
Change 1: Add field `expirationDate` to `ExampleDTO`
Change 2: Modify validation in `ExampleValidator` to check expiration
Change 3: Remove deprecated endpoint `/api/v1/example/legacy`
```

If the spec describes existing behavior (not changes), flag as **SCOPE CREEP** — that content should not be in the spec.

### Step 3: Classify each change with delta marker

For each change, assign exactly one marker:

| Change | Marker | Rationale |
|--------|--------|-----------|
| New field, endpoint, class, method | **ADDED** | Did not exist before |
| Altered validation, logic, signature, contract | **MODIFIED** | Exists but behavior changes |
| Deprecated, deleted, disabled functionality | **REMOVED** | Will cease to exist |

**Ambiguity rule**: If unsure between MODIFIED and ADDED, check if the artifact (file, method, field) exists:
- Artifact exists → MODIFIED
- Artifact does not exist → ADDED

### Step 4: Validate each delta type

#### 4.1 ADDED validation

For each ADDED item:
1. Check constitution compatibility:
   - Does it violate any non-negotiable?
   - Does it introduce a term not in glossary?
2. Check pattern conformance:
   - Does it follow an existing pattern from pattern-catalog?
   - If deviating, is justification in spec?

**Pass criteria**: No constitution violations, pattern-conformant or justified deviation.

#### 4.2 MODIFIED validation

For each MODIFIED item:
1. Check if touched file is in protected-areas.md
2. If protected:
   - Identify action policy tier (ALLOWED / ALLOWED-WITH-REVIEW / RESTRICTED / FORBIDDEN)
   - If RESTRICTED or FORBIDDEN → flag for explicit approval
3. Check backward compatibility:
   - Does modification break existing contracts?
   - If breaking, is it documented as intentional?

**Pass criteria**: Not FORBIDDEN, appropriate approval for RESTRICTED, backward-compatibility addressed.

#### 4.3 REMOVED validation

For each REMOVED item:
1. Check if referenced by other components (grep for usages)
2. Check if in protected-areas.md
3. If protected:
   - REMOVED from protected area = FORBIDDEN unless explicit compliance approval
4. Verify deprecation path:
   - Was it deprecated in prior release?
   - Is migration path documented?

**Pass criteria**: No orphaned references, deprecation path exists, not FORBIDDEN removal.

### Step 5: Check spec minimality

The spec should contain ONLY:
- Items with delta markers
- Justifications for each delta
- Acceptance criteria for verifying deltas

**Flag as SCOPE CREEP if spec contains**:
- Description of unchanged endpoints
- Existing business rules not being modified
- Historical context not relevant to the delta
- Full system architecture (unless adding new component)

Calculate:
```
Delta ratio = (ADDED + MODIFIED + REMOVED items) / (total items in spec)
```

- Delta ratio < 0.7 → WARNING: spec may be overscoped
- Delta ratio < 0.5 → BLOCK: spec describes too much non-delta content

### Step 6: Generate delta-marked output

Produce structured output:

```markdown
## Delta Analysis

### ADDED (N items)
| Item | Location | Constitution Check | Pattern Check |
|------|----------|-------------------|---------------|
| {item} | {file:line} | ✓ PASS | ✓ Follows DAT-01 |

### MODIFIED (N items)
| Item | Location | Protected? | Policy Tier | Approval Required |
|------|----------|------------|-------------|-------------------|
| {item} | {file:line} | Yes | RESTRICTED | Tech Lead + Compliance |

### REMOVED (N items)
| Item | Location | Protected? | Deprecation Path | Approval Required |
|------|----------|------------|------------------|-------------------|
| {item} | {file:line} | No | v2.3 deprecated | None |

## Validation Summary

- ADDED: {N} items, {pass/fail} constitution, {pass/fail} patterns
- MODIFIED: {N} items, {N} in protected areas, {N} need approval
- REMOVED: {N} items, {N} with deprecation path

## Scope Check

- Total items in spec: {N}
- Delta items: {N}
- Delta ratio: {X}%
- Status: {PASS | WARNING | BLOCK}

## Blockers

{List any FORBIDDEN actions or unresolved issues}

## Approval Requirements

{Consolidated list of approvals needed before implementation}
```

### Step 7: Surface checkpoint

Present delta analysis to user:

```
DELTA MARKER ANALYSIS COMPLETE

Spec: {spec path}

  ADDED:    {N} items ({pass/warn/block})
  MODIFIED: {N} items ({N} need approval)
  REMOVED:  {N} items ({pass/warn/block})

Delta ratio: {X}% — {PASS | WARNING | BLOCK}

Blockers: {N}
Approvals needed: {N}

Recommendation: {PROCEED | FIX SCOPE | AWAIT APPROVALS}
```

WAIT for user decision before proceeding.

## Rules

<rules>
  <rule severity="block">
    NEVER proceed with MODIFIED on FORBIDDEN protected area without explicit compliance sign-off documented in spec.
  </rule>
  <rule severity="block">
    NEVER approve REMOVED on protected area without deprecation path. Removal without migration = broken downstream.
  </rule>
  <rule severity="block">
    NEVER accept spec with delta ratio < 0.5. Spec is describing the system, not the change.
  </rule>
  <rule severity="warn">
    If ADDED introduces term not in glossary, flag but do not block. Term can be added as part of implementation.
  </rule>
  <rule severity="warn">
    If MODIFIED touches > 5 files, verify this is a cohesive change, not scope creep.
  </rule>
  <rule severity="warn">
    If REMOVED has no deprecation history, recommend adding deprecation annotation before removal.
  </rule>
</rules>

## Integration with other workflows

| Workflow | Integration point |
|----------|-------------------|
| `/roadmap-create-spec` | Run `/spec-delta-markers` after spec draft to validate |
| `/roadmap-plan` | Plan should only include delta items, not unchanged code |
| `/roadmap-implement` | Implementation touches only delta-marked locations |
| `/validate-spec-size` | Delta ratio contributes to size validation |

## Theoretical grounding

- **OpenSpec (Fission-AI)**: Open-source framework adopting delta markers as standard for brownfield SDD
- **Birgitta Böckeler (Thoughtworks)**: Taxonomy of spec-first vs spec-anchored vs spec-as-source. Brownfield-first = spec-anchored
- **Detect-protected-areas skill**: Provides the policy context for MODIFIED/REMOVED validation

## Example: Small feature on legacy module

**Without delta markers** (inviable):
```
Spec must describe:
- All 47 existing endpoints in ExampleModule
- All validation rules (32 documented, ~50 undocumented)
- All downstream consumers (8 services)
- Full data model (23 tables)
```

**With delta markers** (viable):
```
ADDED:
- Field `expirationDate` on ExampleDTO

MODIFIED:
- ExampleValidator: add expiration check (protected: NO)

REMOVED:
- None

Delta ratio: 100% (2 delta items / 2 total items)
```

Spec fits in 200 instructions. Reviewable. Implementable.

## Output

- Delta analysis (inline or appended to spec)
- Validation summary
- Approval requirements list
- Recommendation (PROCEED / FIX SCOPE / AWAIT APPROVALS)

[REVIEW-1: Delta ratio thresholds (0.7 warn, 0.5 block) are heuristic. Calibrate after first runs on actual specs.]

[REVIEW-2: FORBIDDEN override flow not fully specified. For enterprise-grade compliance, may need formal exception request process.]

[REVIEW-3: Integration with `/validate-spec-size` mentioned but not implemented. Consider unifying size and delta validations.]

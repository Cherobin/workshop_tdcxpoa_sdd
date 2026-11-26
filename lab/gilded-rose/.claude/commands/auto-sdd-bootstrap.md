---
description: Automatically execute complete SDD bootstrap and spec creation from ticket
---

# Auto SDD Bootstrap

This workflow automatically executes the complete SDD bootstrap sequence and creates a spec from the ticket metadata.

## Prerequisites

- Workspace prepared by `auto_ticket_to_sdd.sh` or `auto_ticket_to_sdd.ps1`
- File exists: `docs/sdd/.ticket-metadata.json`
- File exists: `SDD_BOOTSTRAP_INSTRUCTIONS.md`

## Execution Mode

This workflow runs **automatically** with minimal user intervention. It respects checkpoint discipline but executes phases sequentially.

## Phase 1: Bootstrap Core SDD Artifacts

Execute these workflows automatically in sequence:

### Step 1: Bootstrap Constitution
// turbo
Execute `/bootstrap-constitution`

Wait for completion. Verify `docs/sdd/constitution.md` exists.

**Checkpoint**: If constitution conflicts with existing code patterns, surface the conflict and wait for resolution.

### Step 2: Bootstrap Coding Conventions
// turbo
Execute `/bootstrap-coding-conventions`

Wait for completion. Verify `docs/sdd/coding-conventions.md` exists.

**Checkpoint**: If security/compliance patterns show <98% adoption, surface the gap and wait for acknowledgment.

### Step 3: Bootstrap Brownfield (Pattern Catalog + Glossary + Protected Areas)
// turbo
Execute `/bootstrap-brownfield`

This runs three skills:
- `analyze-codebase-patterns` → `pattern-catalog.md`
- `extract-domain-terms` → `glossary.md`
- `detect-protected-areas` → `protected-areas.md`

Wait for completion. Verify:
- `docs/sdd/pattern-catalog.md` exists
- `docs/sdd/glossary.md` exists
- `docs/sdd/protected-areas.md` exists
- `docs/sdd/bootstrap-report.md` exists

**Checkpoint**: Review bootstrap-report.md for any critical findings (security <98%, compliance gaps, etc.). Surface and wait if critical issues found.

### Step 4: Select Canonical Examples
// turbo
Execute `/bootstrap-select-examples`

Wait for completion. Verify `docs/sdd/examples/` directory has annotated code extracts.

**Checkpoint**: If no canonical examples found for critical patterns (Security, Audit), surface the gap and wait for acknowledgment.

## Phase 1.5: Validate Ticket Quality (Recommended)

**CHECKPOINT**: Before proceeding to spec creation, validate ticket information quality.

### Step 5: Validate Ticket Quality
// turbo
Execute `/validate-ticket-quality`

This analyzes the ticket metadata for:
- Semantic clarity (ambiguous terms like "schema", "create", "fix")
- Technical completeness (target files, approach, pattern references)
- Acceptance criteria quality (verifiable, specific)
- Contextual alignment (matches codebase reality)

**Scoring**:
| Score | Status | Action |
|-------|--------|--------|
| 80-100 | PASS | Proceed to Phase 2 |
| 60-79 | NEEDS_CLARIFICATION | Present clarification requests, wait |
| 0-59 | FAIL | Return ticket with feedback |

Wait for completion. Verify `docs/sdd/specs/{ticket.id}/validation-report.md` exists.

**Checkpoint**: If score < 60, STOP and return clarification requests to ticket author. Do NOT proceed to spec creation with insufficient ticket information.

---

## Phase 2: Create Spec from Ticket

**MANDATORY CHECKPOINT**: Phase 1 and Phase 1.5 must be complete before proceeding. Verify:
- ✓ constitution.md
- ✓ glossary.md
- ✓ coding-conventions.md
- ✓ pattern-catalog.md
- ✓ protected-areas.md
- ✓ examples/ (with content)
- ✓ validation-report.md (score >= 60 or explicit override)

### Step 6: Read Ticket Metadata

Read `docs/sdd/.ticket-metadata.json` and extract:
- `id` - Ticket ID (e.g., PROJ-123)
- `title` - Ticket title
- `description` - Detailed description
- `acceptance_criteria` - List of criteria
- `metadata.story_link` - ticket tracker link
- `metadata.merge_request` - MR link
- `metadata.commit_hash` - Commit hash
- `metadata.repo_name` - Repository name

### Step 7: Create Spec Directory

Create directory: `docs/sdd/specs/{ticket.id}/`

### Step 8: Generate Spec

Execute `/roadmap-create-spec` with the following context:

**Feature ID**: `{ticket.id}`

**Ticket Information**:
- Title: `{ticket.title}`
- Description: `{ticket.description}`
- Acceptance Criteria: `{ticket.acceptance_criteria}`
- Ticket tracker: `{metadata.story_link}`
- MR: `{metadata.merge_request}`

**Cross-Reference Requirements**:
1. Use vocabulary from `glossary.md`
2. Reference patterns from `pattern-catalog.md`
3. Follow conventions from `coding-conventions.md`
4. Respect constraints from `protected-areas.md`
5. Align with principles from `constitution.md`

**Spec Structure**:
```markdown
# Spec: {ticket.id} - {ticket.title}

## Context
[From ticket description and codebase analysis]

## Requirements
[From ticket description and acceptance criteria]

## Patterns Referenced
[From pattern-catalog.md]

## Protected Areas
[From protected-areas.md - if any files touched]

## Acceptance Criteria
[From ticket.acceptance_criteria]

## Non-Goals
[Explicit scope boundaries]

## References
- Ticket tracker: {story_link}
- MR: {merge_request}
- Commit: {commit_hash}
```

**Checkpoint**: If spec references patterns that don't exist in pattern-catalog.md, surface the gap and wait for resolution.

**Checkpoint**: If spec proposes changes to protected areas, surface the action policy and wait for approval.

### Step 9: Validate Delta Markers
// turbo
Execute `/spec-delta-markers`

This validates the spec uses brownfield-first delta markers:
- Each change classified as ADDED / MODIFIED / REMOVED
- ADDED items checked against constitution and patterns
- MODIFIED items checked against protected-areas policies
- REMOVED items verified to have deprecation path
- Delta ratio >= 50% (spec focuses on changes, not entire system)

Wait for completion. Verify delta analysis produced.

**Checkpoint**: If delta ratio < 70%, spec may be overscoped. Surface and wait for scope reduction or explicit override.

**Checkpoint**: If MODIFIED items touch RESTRICTED protected areas, surface approval requirements before proceeding.

### Step 10: Validate Spec Size
// turbo
Execute `/validate-spec-size`

Verify spec meets sizing constraints.

**Checkpoint**: If spec is oversized, surface the issue and wait for scope reduction.

## Phase 3: Summary and Next Steps

### Step 11: Generate Summary

Create a summary report:

```markdown
# SDD Bootstrap Complete

## Artifacts Created
- ✓ docs/sdd/constitution.md
- ✓ docs/sdd/glossary.md
- ✓ docs/sdd/coding-conventions.md
- ✓ docs/sdd/pattern-catalog.md
- ✓ docs/sdd/protected-areas.md
- ✓ docs/sdd/examples/ (N examples)
- ✓ docs/sdd/specs/{ticket.id}/spec.md

## Ticket Information
- ID: {ticket.id}
- Title: {ticket.title}
- Repository: {repo_name}
- Commit: {commit_hash}

## Pattern Catalog Summary
[From bootstrap-report.md]
- Total patterns: X
- Security patterns: Y (Z% adoption)
- Compliance patterns: A (B% adoption)

## Protected Areas Summary
[From protected-areas.md]
- Files protected: N
- Categories: [list]

## Spec Summary
- Feature: {ticket.id}
- Patterns referenced: [list]
- Protected areas touched: [list if any]
- Size: [within constraints]

## Next Steps

The spec is ready for planning. To proceed:

1. Review the spec: `docs/sdd/specs/{ticket.id}/spec.md`
2. Create plan: `/roadmap-plan`
3. Create tasks: `/roadmap-tasks`
4. Implement: `/roadmap-implement`

## Compliance Status
- ✓ Spec before code (Principle 1)
- ✓ Glossary vocabulary used (Principle 4)
- ✓ Pattern catalog referenced (Principle 5)
- ✓ Protected areas identified (Principle 6)
- ✓ Checkpoint discipline followed
```

Save this summary to: `docs/sdd/BOOTSTRAP_SUMMARY.md`

## Checkpoint Summary

This workflow includes the following mandatory checkpoints:

1. **Checkpoint 3**: When SDD artifacts conflict (constitution vs. code patterns)
2. **Checkpoint 4**: When spec is underspecified (missing pattern definitions)
3. **Checkpoint 5**: Between phases (bootstrap → validation → spec)
4. **Checkpoint 1**: Before changes to protected areas (in spec)
5. **Checkpoint 6**: When ticket validation fails (score < 60)

Soft checkpoints:
- Pattern deviation (if spec proposes non-catalog patterns)
- New glossary terms (if spec introduces undefined terms)
- Threshold downgrade (if security/compliance <98%)
- Ticket quality warnings (score 60-79, proceed with caution)

## Error Handling

If any step fails:

1. **Constitution bootstrap fails**: Check for conflicting product requirements
2. **Glossary bootstrap fails**: Check for ambiguous domain terms
3. **Pattern catalog fails**: Review bootstrap-report.md for extraction issues
4. **Protected areas fails**: Check for incomplete category definitions
5. **Spec creation fails**: Verify ticket metadata is complete and valid

## Turbo Mode

Steps marked with `// turbo` can auto-run if:
- No conflicts detected
- No critical gaps found
- No protected areas require approval

## Manual Override

To execute this workflow manually (step-by-step):
1. Follow `SDD_BOOTSTRAP_INSTRUCTIONS.md`
2. Execute each workflow individually
3. Review output before proceeding

## Optional: Compare Spec vs Implementation (Manual Only)

**This step is NOT executed automatically.** Run manually when needed:

```
@[/compare-spec-vs-implementation]
```

This will:
- Compare spec requirements vs actual implementation (if diff files exist)
- Calculate alignment score
- Identify gaps and deviations
- Generate comparison report at `docs/sdd/specs/{ticket-id}/SPEC_VS_IMPLEMENTATION.md`

**Note**: This step requires access to `../02_analysis/diff_files/` which is outside the workspace. Only run this if you want to compare against an existing implementation.

## Compliance Notes

This workflow is calibrated for a strict `{compliance-profile}`:
- Security patterns: 98% threshold (non-negotiable)
- Audit patterns: 98% threshold (non-negotiable)
- Compliance patterns: 98% threshold (non-negotiable)
- Protected areas: RESTRICTED by default

Lower-stakes projects may relax thresholds but must maintain spec-before-code discipline.

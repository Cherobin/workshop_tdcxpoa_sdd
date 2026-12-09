---
description: Validate specification sizing constraints before implementation
---

# Validate Spec Size Workflow

This workflow enforces the 200-instruction ceiling for specifications and routes features to appropriate lifecycle based on complexity.

## When to use

- Before starting implementation from a spec
- After generating a new spec.md
- When reviewing a spec PR
- When a spec feels "too large"

## Prerequisites

- Spec file exists at `docs/sdd/specs/{feature-id}/spec.md`
- Spec follows standard format (instructions as bullets, numbers, or imperative verbs)

## Steps

### 1. Count instructions in spec

Count lines that represent actionable instructions:
- Lines starting with `-`, `*`, `+` (bullets)
- Lines starting with numbers (`1.`, `2.`, etc.)
- Lines starting with imperative verbs (`Implement`, `Create`, `Add`, `Modify`, `Remove`, `Validate`, etc.)

**Exclude from count**:
- Headings (`#`, `##`, etc.)
- Explanatory paragraphs
- Examples (unless they define requirements)
- Metadata sections

**Example**:
```markdown
## Feature: Add ExampleEntity Validation

Implement the following validation rules:
- Identifier must be alphanumeric              ← COUNT (1)
- Identifier length between 5-20 characters    ← COUNT (2)
- Identifier must exist in catalog             ← COUNT (3)

When validation fails, return 400 error.      ← DON'T COUNT (explanation)

Create endpoint POST /api/example/validate    ← COUNT (4)
Add unit tests for all validation rules       ← COUNT (5)
```
**Instruction count**: 5

### 2. Check against ceiling

**If count ≤ 200**:
- ✅ Spec size is acceptable
- Proceed to Step 3 (complexity scoring)

**If count > 200**:
- ⚠️ STOP - Spec exceeds ceiling
- Decompose into sub-specs (see Step 2a)
- Do NOT proceed to implementation

### 2a. Decompose oversized spec

When spec exceeds 200 instructions:

1. **Identify natural boundaries**:
   - Core CRUD operations
   - Validation rules
   - Integration points
   - UI components
   - Background jobs

2. **Create sub-specs**:
   ```
   docs/sdd/specs/{feature-id}/
   ├── spec.md (master - references sub-specs)
   ├── sub-specs/
   │   ├── core-crud.md (≤200 instructions)
   │   ├── validation.md (≤200 instructions)
   │   └── integration.md (≤200 instructions)
   ```

3. **Document dependencies**:
   ```markdown
   ## Sub-Spec Dependencies
   
   1. core-crud.md (no dependencies)
   2. validation.md (depends on: core-crud)
   3. integration.md (depends on: core-crud, validation)
   ```

4. **Validate each sub-spec** independently (repeat this workflow)

### 3. Calculate AI-DLC complexity score

Score the feature across 5 dimensions (1-3 points each):

#### Dimension 1: Scope
- **1 point**: Single file modification
- **2 points**: Multiple files in same module
- **3 points**: Multiple services/modules

#### Dimension 2: Risk
- **1 point**: No breaking changes, isolated feature
- **2 points**: May break existing functionality, needs careful testing
- **3 points**: Production data impact, migration required

#### Dimension 3: Ambiguity
- **1 point**: Clear requirements, all questions answered
- **2 points**: Some open questions, needs clarification
- **3 points**: Many unknowns, significant discovery needed

#### Dimension 4: Architecture
- **1 point**: Follows existing patterns from pattern-catalog.md
- **2 points**: Small architectural novelty, minor pattern deviation
- **3 points**: New architecture, no existing pattern

#### Dimension 5: User Impact
- **1 point**: Internal only, no user-facing changes
- **2 points**: Indirect user impact (performance, backend changes)
- **3 points**: Direct user-facing changes (UI, API contract)

**Calculate total**: Sum of all 5 dimensions (5-15 points)

### 4. Route to lifecycle

Based on total complexity score:

#### Fast Track (5-7 points)
- **Process**: No ceremony, implement directly
- **Requirements**:
  - Brief commit message referencing spec
  - Self-review against pattern-catalog.md
  - Standard PR review
- **Example**: Bug fix, logging improvement, performance optimization

#### Standard (8-11 points)
- **Process**: Lightweight spec + approval
- **Requirements**:
  - Spec in `docs/sdd/specs/{feature-id}/spec.md`
  - Technical lead approval on spec
  - Implementation follows spec
  - PR review includes spec compliance check
- **Example**: New endpoint, validation rules, integration with existing service

#### Full Lifecycle (12-15 points)
- **Process**: Complete SDD lifecycle
- **Requirements**:
  1. Spec: `docs/sdd/specs/{feature-id}/spec.md` (this workflow)
  2. Plan: `docs/sdd/specs/{feature-id}/plan.md` (technical approach)
  3. Tasks: `docs/sdd/specs/{feature-id}/tasks.md` (decomposed work)
  4. Implementation: Code following plan + tasks
  5. Validation: Tests + compliance checks
- **Example**: New service, major refactor, architectural change

### 5. Document sizing decision

Add metadata to spec.md:

```markdown
---
spec_id: {feature-id}
instruction_count: {count}
complexity_score: {score}
lifecycle: {Fast Track | Standard | Full Lifecycle}
validated_by: {your-name}
validated_date: {YYYY-MM-DD}
---
```

### 6. Proceed or decompose

**If Fast Track or Standard**:
- ✅ Proceed to implementation
- Follow appropriate lifecycle process

**If Full Lifecycle**:
- ✅ Proceed to `/roadmap-plan` workflow
- Generate plan.md before implementation

**If oversized (>200)**:
- ⚠️ Return to Step 2a
- Decompose and re-validate

## Example Scoring

### Example 1: Add ExampleEntity Validation Endpoint

**Instruction count**: 45
**Complexity scoring**:
- Scope: 1 (single service, multiple files)
- Risk: 1 (no breaking changes)
- Ambiguity: 1 (clear requirements)
- Architecture: 1 (follows existing REST pattern)
- User Impact: 2 (indirect - API consumers affected)
- **Total**: 6 points

**Routing**: Fast Track
**Action**: Implement directly with standard PR review

---

### Example 2: Migrate to a New Security Framework

**Instruction count**: 180
**Complexity scoring**:
- Scope: 3 (all services affected)
- Risk: 3 (production data, authentication changes)
- Ambiguity: 2 (some migration unknowns)
- Architecture: 3 (new security framework)
- User Impact: 3 (authentication changes affect all users)
- **Total**: 14 points

**Routing**: Full Lifecycle
**Action**: Create plan.md and tasks.md before implementation

---

### Example 3: Large Feature (250 instructions)

**Instruction count**: 250 ⚠️ EXCEEDS CEILING
**Action**: Decompose into sub-specs

**Decomposition**:
- Sub-spec A: Core CRUD (120 instructions) → Score: 8 → Standard
- Sub-spec B: Validation Rules (80 instructions) → Score: 6 → Fast Track
- Sub-spec C: Integration (50 instructions) → Score: 7 → Fast Track

**Implementation order**: A → B → C (based on dependencies)

## Validation Checklist

Before proceeding to implementation:

- [ ] Instruction count ≤ 200 (or decomposed if >200)
- [ ] Complexity score calculated (5-15 points)
- [ ] Lifecycle route determined (Fast Track / Standard / Full)
- [ ] Metadata added to spec.md
- [ ] Dependencies documented (if sub-specs exist)
- [ ] Approval obtained (if Standard or Full Lifecycle)

## Common Mistakes

❌ **Counting explanatory paragraphs as instructions**
✅ Only count actionable requirements

❌ **Skipping decomposition when >200 instructions**
✅ Always decompose - LLM quality degrades above ceiling

❌ **Underestimating complexity to avoid Full Lifecycle**
✅ Honest scoring prevents rework and technical debt

❌ **Implementing before validation**
✅ Validate first - saves time on oversized specs

## References

- Constitution: Section 11 (Specification Sizing Constraints)
- HumanLayer 2025: "LLM quality degradation above 200 instructions"
- Haberlah 2025: "How to write PRDs for AI Coding Agents"
- Windsurf limits: 12K chars/file, 20 tool calls/prompt

## Related Workflows

- `/roadmap-create-spec` - Generate spec from a ticket
- `/roadmap-plan` - Create technical plan from spec
- `/roadmap-tasks` - Decompose plan into tasks
- `/roadmap-implement` - Execute implementation

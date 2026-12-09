---
description: Validate ticket information quality before spec creation. Identifies gaps, ambiguities, and requests clarification. Produces validation report with quality score and required clarifications.
---

# Workflow: /validate-ticket-quality

Analyze ticket metadata to determine if it contains sufficient information for accurate spec generation. This workflow gates `/roadmap-create-spec` — tickets that fail validation should not proceed to spec creation.

## When to run

- BEFORE `/roadmap-create-spec`
- When ticket metadata file is provided
- As part of `/auto-sdd-bootstrap` (optional pre-check)

## When NOT to run

- Ticket has already been validated and approved
- Working from a detailed design document instead of a ticket

## Input

- `docs/sdd/.ticket-metadata.json` — the ticket to validate
- `docs/sdd/pattern-catalog.md` — for pattern reference validation
- `docs/sdd/glossary.md` — for terminology validation

## Quality Dimensions

### Dimension 1: Semantic Clarity (Weight: 25%)

Does the ticket unambiguously describe WHAT needs to be done?

| Check | Pass Criteria | Failure Indicator |
|-------|---------------|-------------------|
| Title clarity | Action verb + specific target | Vague nouns like "schema", "setup", "fix" without context |
| Description specificity | Describes current state AND desired state | Only describes problem, not solution |
| Ambiguous terms | Domain terms match glossary | Uses synonyms or undefined terms |

**Red flags**:
- "Create schema" (schema = table? persistence wiring? documentation?)
- "Fix the issue" (which issue?)
- "Implement feature" (what feature specifically?)

### Dimension 2: Technical Completeness (Weight: 30%)

Does the ticket specify HOW at a sufficient level?

| Check | Pass Criteria | Failure Indicator |
|-------|---------------|-------------------|
| Target files | At least one file path or component named | No file references |
| Technical approach | Pattern or implementation strategy mentioned | "TBD" or blank |
| Dependencies | External dependencies listed | Assumes prerequisites without stating |
| Pattern reference | Similar existing code cited if applicable | No reference when pattern exists |

**Red flags**:
- `files_changed: N` but no file paths listed
- Technical requirements say "implement" without specifying how
- No pattern reference when codebase has established patterns

### Dimension 3: Acceptance Criteria Quality (Weight: 25%)

Are acceptance criteria verifiable and complete?

| Check | Pass Criteria | Failure Indicator |
|-------|---------------|-------------------|
| Verifiability | Each AC has observable outcome | Vague ACs like "follows best practices" |
| Coverage | ACs cover all deliverables | Deliverables without corresponding AC |
| Testability | ACs can be validated by test or inspection | Subjective ACs |

**Red flags**:
- "Works correctly" (not testable)
- "Follows existing patterns" (which patterns?)
- Fewer ACs than deliverables

### Dimension 4: Contextual Alignment (Weight: 20%)

Does the ticket align with codebase reality?

| Check | Pass Criteria | Failure Indicator |
|-------|---------------|-------------------|
| Entity exists | Referenced entities exist in codebase | References non-existent code |
| Pattern consistency | Approach matches established patterns | Contradicts existing patterns |
| Terminology | Uses canonical glossary terms | Introduces new terms without definition |

**Red flags**:
- Ticket says "create" but code already exists
- Approach differs from similar features without justification
- Uses synonym for canonical term (e.g., "customer" vs the canonical "account")

## Validation Steps

### Step 1: Load context

Read:
1. `docs/sdd/.ticket-metadata.json`
2. `docs/sdd/pattern-catalog.md`
3. `docs/sdd/glossary.md`

### Step 2: Semantic analysis

For each field in ticket metadata:
1. Check for ambiguous terms (list them)
2. **Apply ambiguity penalties** (see Ambiguity Penalty System section)
3. Check for glossary alignment
4. Check for action clarity

Score: 0-25 points (after penalties, minimum 0)

### Step 3: Technical completeness check

1. Are target files specified?
2. Is technical approach clear?
3. Are dependencies listed?
4. Is there a pattern reference (if applicable)?

Score: 0-30 points

### Step 4: Acceptance criteria analysis

For each AC:
1. Is it verifiable? (yes/no)
2. Is it specific? (yes/no)
3. Does it map to a deliverable? (yes/no)

Score: 0-25 points

### Step 5: Contextual validation

1. Search codebase for entities mentioned in ticket
2. Check if approach aligns with similar existing features
3. Verify terminology against glossary

Score: 0-20 points

### Step 6: Generate validation report

Create `docs/sdd/specs/{ticket-id}/validation-report.md`:

```markdown
# Ticket Validation Report: {ticket-id}

**Validation Date**: {date}
**Overall Score**: {X}/100
**Status**: {PASS | NEEDS_CLARIFICATION | FAIL}

## Score Breakdown

| Dimension | Score | Max | Status |
|-----------|-------|-----|--------|
| Semantic Clarity | X | 25 | |
| Technical Completeness | X | 30 | |
| Acceptance Criteria | X | 25 | |
| Contextual Alignment | X | 20 | |

## Issues Found

### Critical (Blocks spec creation)
{List issues that must be resolved}

### Major (Should be resolved)
{List issues that should be clarified}

### Minor (Nice to have)
{List improvements}

## Clarification Requests

{Numbered list of specific questions to ask ticket author}

## Recommendations

{Suggested improvements to ticket before proceeding}
```

### Step 7: Determine action

| Score | Status | Action |
|-------|--------|--------|
| 80-100 | PASS | Proceed to `/roadmap-create-spec` |
| 60-79 | NEEDS_CLARIFICATION | Present clarification requests, wait for response |
| 0-59 | FAIL | Return to ticket author with detailed feedback |

## Clarification Request Template

When requesting clarification, use this structure:

```markdown
## Clarification Required: {ticket-id}

The following information is needed before spec creation can proceed:

### Technical Clarifications
1. {Specific question about approach}
2. {Specific question about target files}

### Scope Clarifications
1. {Question about what's in/out of scope}

### Dependency Clarifications
1. {Question about prerequisites}

### Terminology Clarifications
1. {Question about ambiguous terms}

Please update the ticket or respond with answers to proceed.
```

## Ambiguous Term Detection

Common ambiguous terms to flag:

| Term | Possible Meanings | Clarification Needed |
|------|-------------------|---------------------|
| "schema" | DDL, persistence wiring, API schema, documentation | Which type? |
| "create" | New code, configuration, documentation | Create what artifact? |
| "update" | Code change, data migration, config change | Update what specifically? |
| "fix" | Bug fix, refactor, workaround | What's broken and how to fix? |
| "implement" | New feature, wire existing, integrate | What's the implementation approach? |
| "API" | REST endpoint, persistence routine, interface | Which layer? |
| "endpoint" | New endpoint, modify existing, document | Which action? |

## Ambiguity Penalty System

**Purpose**: Prevent spec creation when ticket terminology is too vague to derive correct deliverables.

### Point Deductions

Apply these penalties during Step 2 (Semantic Analysis):

| Ambiguous Term | Context | Penalty | Rationale |
|----------------|---------|---------|----------|
| "schema" | Without specifying table/annotation/persistence-wiring/documentation | **-10** | Led to wrong deliverable in a real ticket |
| "create" | Without specifying artifact type (file, annotation, config) | **-10** | Creates vs wires vs documents are different tasks |
| "fix" | Without specifying current vs expected behavior | **-15** | Bug fix vs missing feature vs refactor require different approaches |
| "API" | Without specifying REST/persistence/service layer | **-10** | Three different implementation targets |
| "implement" | Without referencing pattern or approach | **-8** | New code vs wiring existing infrastructure |
| "update" | Without specifying what changes (code, data, config) | **-8** | Scope varies dramatically |
| "setup" / "configure" | Without listing specific configurations | **-8** | Vague scope |
| "integrate" | Without specifying integration points | **-10** | API, database, event, or file integration? |

### Ambiguity Threshold

| Total Ambiguity Penalty | Action |
|-------------------------|--------|
| 0 to -15 | Minor ambiguity — proceed with caution, document assumptions |
| -16 to -30 | Moderate ambiguity — **NEEDS_CLARIFICATION** mandatory |
| -31 or worse | High ambiguity — **FAIL** ticket, return for rewrite |

### Scoring Integration

Ambiguity penalties are applied to the **Semantic Clarity** dimension:

```
Semantic Clarity Score = Base Score (0-25) + Ambiguity Penalty (negative)
Minimum Score = 0 (cannot go negative)
```

**Example**: PROJ-123
- Base Semantic Score: 15/25 (reasonable title structure)
- Ambiguity Penalties:
  - "schema" without specifying type: -10
  - "create" without specifying artifact: -10
- Adjusted Score: max(0, 15 - 20) = **0/25**
- Result: Score drops from borderline to definite FAIL

## Pattern Detection Heuristic

When ticket mentions an entity, check pattern catalog:

1. Find similar entities in codebase
2. Check how they handle the same operation
3. Flag if ticket approach differs from established pattern

Example:
- Ticket: "Create schema for ExampleEntity CRUD"
- Codebase: ReferenceEntity follows the canonical persistence pattern
- Flag: "ExampleEntity should likely follow the ReferenceEntity canonical persistence pattern. Please confirm."

## Rules

<rules>
  <rule severity="block">
    NEVER proceed to spec creation with score below 60. Return for clarification.
  </rule>
  <rule severity="block">
    NEVER assume meaning of ambiguous terms. Always flag for clarification.
  </rule>
  <rule severity="block">
    If total ambiguity penalty exceeds -30, ticket MUST be returned for rewrite regardless of other scores.
  </rule>
  <rule severity="block">
    If "schema" appears without clarification AND a similar entity follows the canonical persistence pattern, BLOCK until clarified.
  </rule>
  <rule severity="warn">
    If similar pattern exists in codebase but ticket doesn't reference it, flag as potential gap.
  </rule>
  <rule severity="warn">
    If files_changed count doesn't match target_files list, flag inconsistency.
  </rule>
  <rule severity="warn">
    If ticket says "create" but infrastructure already exists (persistence routines, tables), flag as potential wiring task.
  </rule>
</rules>

## Output

- `docs/sdd/specs/{ticket-id}/validation-report.md`
- Console summary with score and recommended action
- Clarification request list (if applicable)

## Integration with /auto-sdd-bootstrap

Add as optional pre-check:

```
Phase 1.5: Validate Ticket Quality (optional but recommended)
  - Run /validate-ticket-quality
  - If PASS: continue to Phase 2
  - If NEEDS_CLARIFICATION: pause and request info
  - If FAIL: abort and return ticket
```

## Example: PROJ-123 (Would Have Failed)

Running this workflow on the PROJ-123 ticket would produce:

### Ambiguity Penalty Calculation

| Term | Penalty | Reason |
|------|---------|--------|
| "schema" | -10 | Not specified: DDL, persistence wiring, or documentation |
| "create" | -10 | Not specified: new artifact or wire existing |
| **Total Penalty** | **-20** | Moderate ambiguity — NEEDS_CLARIFICATION mandatory |

### Dimension Scores

| Dimension | Raw Score | Penalty | Final | Issues |
|-----------|-----------|---------|-------|--------|
| Semantic Clarity | 15/25 | -20 | **0/25** | "schema" and "create" ambiguous |
| Technical Completeness | 5/30 | — | 5/30 | No files, no approach, no pattern ref |
| Acceptance Criteria | 15/25 | — | 15/25 | "follows existing patterns" not specific |
| Contextual Alignment | 10/20 | — | 10/20 | ReferenceEntity pattern not referenced |

**Total: 30/100 — FAIL**

### Clarification Requests (would have been generated)

1. **"Schema" disambiguation**: Does this mean:
   - (a) Create new database table/columns (DDL)?
   - (b) Add canonical persistence wiring to the entity?
   - (c) Create schema documentation file?
   
2. **"Create" disambiguation**: Does this mean:
   - (a) Create new artifacts that don't exist?
   - (b) Wire existing infrastructure (persistence routines already exist)?
   
3. **Pattern reference**: ReferenceEntity follows the canonical persistence pattern for CRUD. Should ExampleEntity follow this pattern?

4. **Infrastructure check**: Do the persistence routines `example_entity.create/update/delete` already exist in the database?

5. **Target files**: Which file(s) will be modified? (e.g., `ExampleEntity.ext`)

### Correct Answers (from actual implementation)

| Question | Answer | Implication |
|----------|--------|-------------|
| Schema means? | (b) Persistence wiring | Modify entity, not create DDL |
| Create means? | (b) Wire existing | Persistence routines already exist |
| Follow pattern? | Yes, DAT-01 | Add canonical persistence wiring |
| Persistence routines exist? | Yes | No database changes needed |
| Target file | `ExampleEntity.ext` | Single file modification |

**Lesson**: If these clarifications had been obtained, the spec would have correctly identified the deliverable as "add canonical persistence wiring" rather than "create documentation."

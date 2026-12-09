---
description: Generate a spec.md from a ticket by analyzing code first, cross-referencing patterns, and validating the ticket against codebase reality. Produces docs/sdd/specs/{feature-id}/spec.md.
---

# Workflow: /roadmap-create-spec

Generate a rigorous `spec.md` for a feature based on a ticket. The ticket description is treated as a **starting signal**, not as the source of truth. The codebase is the source of truth.

## When to run

- New ticket needs a spec before implementation begins
- Existing ticket lacks a formal spec and work is about to start
- Ticket description is vague or ambiguous and needs grounding in code reality

## When NOT to run

- Spec already exists and has been accepted for this feature
- The change is trivial (typo, formatting, dependency bump) — use a one-line commit message instead

## Prerequisites

- SDD bootstrap artifacts must exist:
  - `docs/sdd/pattern-catalog.md`
  - `docs/sdd/glossary.md`
  - `docs/sdd/protected-areas.md`
  - `docs/sdd/constitution.md`
- If any artifact is missing, run `/bootstrap-brownfield` first

- Parallel-awareness script must exist and be executable:
  - `.windsurf/scripts/scan-neighbors.sh`
  - If missing, the workflow cannot detect overlap with other in-flight specs and must stop at Step 4.7

- **Recommended**: Ticket validation should pass before spec creation:
  - Run `/validate-ticket-quality` first
  - Score >= 60 required (or explicit override)
  - If score < 60, return ticket for clarification before proceeding

## Input

The user provides the following ticket information (some fields may be missing or incomplete):

- **Ticket ID**: e.g., PROJ-123, TASK-1
- **Title**: ticket title
- **Description**: ticket description (may be vague or ambiguous)
- **Acceptance Criteria** (if any): criteria from the ticket
- **Priority**: ticket priority level
- **Dependencies** (if any): related tickets or features

## Steps

### Step 1: Load SDD artifacts

Read the following files to establish project context:

- `docs/sdd/constitution.md`
- `docs/sdd/pattern-catalog.md`
- `docs/sdd/glossary.md`
- `docs/sdd/protected-areas.md`

Do NOT proceed until all four are loaded. If any is missing, stop and inform the user.

### Step 2: Code analysis (mandatory before any conclusions)

Based on the ticket description, locate ALL files related to the feature:

- Entity / persistence classes
- Controller / API classes
- Service layer classes
- Repository interfaces
- DTOs (creation, update, response)
- Test files
- Configuration files
- Database migration files

For each file found, summarize:
- What exists and is complete
- What is missing or incomplete
- What annotations, patterns, or configurations are absent

### Step 2.5: Disambiguation Check (mandatory)

**Purpose**: Prevent misinterpretation of overloaded terms that lead to wrong deliverables.

For each of these terms found in the ticket, resolve their meaning through code analysis:

| Term | Possible Meanings | Resolution Approach |
|------|-------------------|---------------------|
| "schema" | DDL/table, documentation, ORM mapping/annotations, canonical persistence wiring | Check what exists vs what's missing in entity |
| "create" | New table, new file, new mapping, wire existing infrastructure | Check if infrastructure (persistence hooks, tables) already exists |
| "API" | REST endpoint, internal service API, service method | Check all layers for existing implementations |
| "fix" | Bug fix, missing feature, refactor, configuration | Check existing tests and reported behavior |
| "implement" | New code, wire existing, integrate external | Check for existing infrastructure to wire |
| "update" | Code change, data migration, config change | Check what layer needs modification |

**Resolution Process**:

1. **Identify ambiguous terms** in ticket title and description
2. **Search codebase** for related infrastructure:
   - Does the persistence infrastructure for `{entity}` already exist in the datastore?
   - Does the entity exist but lack the canonical wiring?
   - Does documentation exist but code is missing?
3. **Determine actual meaning** based on what's missing vs what exists
4. **Document the resolution** explicitly in the spec

**Example**: PROJ-123 said "create schema"
- Search: persistence infrastructure for `ExampleEntity` → hooks EXIST
- Search: `ExampleEntity.ext` → entity EXISTS but is not wired to the canonical persistence pattern
- Resolution: "schema" means "wiring to the canonical pattern", not DDL or documentation

**If ambiguity cannot be resolved from code analysis**: STOP and request clarification from ticket author. Do not guess.

### Step 3: Pattern comparison (mandatory — strengthened)

Find at least 2 similar entities or features in the same codebase that are considered complete. Compare them against the feature from the ticket.

**Required analysis for each comparable entity**:

1. **Canonical-element comparison**: List EVERY element (annotation, decorator, config, or wiring — whatever the project's pattern uses) present in the canonical entity but ABSENT in the target entity

   ```
   | Element | Canonical Entity | Target Entity | Gap? |
   |------------|------------------|---------------|------|
   | create-hook | CanonicalEntity.ext:24 | ExampleEntity | YES - MISSING |
   | update-hook | CanonicalEntity.ext:55 | ExampleEntity | YES - MISSING |
   | delete-hook | CanonicalEntity.ext:86 | ExampleEntity | YES - MISSING |
   ```

2. **Infrastructure comparison**: What persistence infrastructure does the canonical entity use?
   - Persistence hooks? Which ones?
   - Triggers?
   - Sequences?
   - Does equivalent infrastructure exist for the target entity?

3. **Configuration comparison**: Are there configurations the canonical entity has that target lacks?

4. **Derive the ACTUAL gap**: The gap is what the canonical entity has that the target entity lacks — NOT what the ticket text says.

**Critical rule**: If the ticket says "create schema" but code comparison shows "missing canonical persistence wiring", the actual deliverable is "add the wiring", not "create schema file".

Use `pattern-catalog.md` to identify which patterns apply. Reference specific file paths and line numbers.

### Step 3.5: Canonical Example Diff (mandatory)

**Purpose**: Derive exact deliverables by comparing target entity line-by-line with canonical example.

**Process**:

1. **Select the canonical example** for the pattern that applies (from pattern-catalog.md)

2. **Perform structured diff**:

   ```
   Canonical: CanonicalEntity.ext
   Target: ExampleEntity.ext

   Lines 1-20 (imports):
   - Canonical has: import for the canonical persistence pattern
   - Target has: (missing)
   - ACTION: Add import

   Lines 21-100 (class-level wiring):
   - Canonical has: create-hook wired to the canonical persistence infrastructure
   - Target has: (missing)
   - ACTION: Add create-hook wired to the ExampleEntity persistence infrastructure
   ```

3. **Generate deliverable list** from diff:
   - Each "missing" item becomes a potential deliverable
   - Each deliverable references the canonical line to follow

**Output format**:

```markdown
## Canonical Example Diff Results

| Element | Canonical Location | Target Status | Action Required |
|---------|-------------------|---------------|------------------|
| create-hook | CanonicalEntity.ext:24-53 | Missing | Add, wired to ExampleEntity persistence infrastructure |
| update-hook | CanonicalEntity.ext:54-80 | Missing | Add, wired to ExampleEntity persistence infrastructure |
| delete-hook | CanonicalEntity.ext:81-85 | Missing | Add, wired to ExampleEntity persistence infrastructure |
| canonical-pattern import | CanonicalEntity.ext:8 | Missing | Add import |
```

### Step 4: Cross-validation (mandatory)

Answer these questions explicitly before writing the spec:

1. **What does the ticket SAY is missing?**
2. **What does the code SHOW is missing?**
3. **Do they agree?** If not, document the divergence. The code analysis prevails.
4. **Are there glossary terms that apply?** Use canonical terms only.
5. **Are any protected areas affected?** If yes, state the policy tier.

### Step 4.5: Inverse Verification (mandatory)

**Purpose**: Prevent confirmation bias by actively seeking evidence that would disprove your conclusion.

**Process**:

1. **State your preliminary conclusion**:

   ```
   Conclusion: "This ticket is about creating schema documentation"
   ```

2. **Ask the inverse question**:

   ```
   "What evidence would DISPROVE this conclusion?"
   ```

3. **Search for disproving evidence**:

   ```
   Inverse check: "If persistence infrastructure exists but isn't wired to the entity,
   the ticket is about wiring, not documentation."

   Search: persistence infrastructure for ExampleEntity
   Result: persistence hooks EXIST

   Search: ExampleEntity.ext for the canonical persistence wiring
   Result: NOT FOUND

   Conclusion DISPROVED: The actual need is wiring, not documentation.
   ```

4. **Revise conclusion if disproved**:

   ```
   Revised conclusion: "This ticket is about adding the canonical persistence wiring
   to connect the entity to existing infrastructure."
   ```

**Inverse verification checklist**:

| Initial Conclusion | Inverse Check | Search For |
|--------------------|---------------|------------|
| "Create documentation" | "Does code need changes?" | Missing wiring, configs |
| "Create new table" | "Does table already exist?" | Entity mapping, DDL scripts |
| "Add persistence hooks" | "Do the hooks already exist?" | persistence infrastructure for `{entity}` |
| "Fix bug" | "Is it a missing feature?" | Test coverage, expected behavior |
| "Default persistence is fine" | "Do similar entities use the canonical pattern?" | Pattern catalog canonical-pattern adoption |

**Rule**: If inverse check finds disproving evidence, you MUST revise your conclusion before proceeding.

### Step 4.7: Detect parallel work and surface conflicts (mandatory)

**Purpose**: Detect conceptual, file-level, or infrastructure overlap with other in-flight specs before generating this one. Steps 2–4.5 established what THIS spec is about with high confidence; this step applies the same skepticism to neighbor branches.

**Calibration note — read before starting**: This step has historically biased toward "no conceptual overlap detected" because false-positives have a named cost (anti-pattern: noise) and false-negatives don't. **Both costs are equal.** A missed conflict surfaces at PR review or merge time and costs hours of rework plus coordination. The default posture when any matrix cell below is uncertain is **FLAG**, not **NO_OVERLAP**. "Insufficient evidence to rule out overlap" is itself an overlap finding and must be recorded as such.

**Source-of-truth note**: A neighbor's `spec.md` is to that neighbor what a ticket is to this spec — a starting signal, not ground truth. Apply the same disambiguation and inverse-verification rigor you applied to your own ticket. Do not read the neighbor's `spec.md` as if it accurately describes what their branch actually changes.

---

#### Step 4.7.1: Execute scan and gather full neighbor context

1. Run the scan script:

   ```bash
   bash .windsurf/scripts/scan-neighbors.sh spec {ticket-id} [branch-pattern]
   ```

   The optional `branch-pattern` parameter allows filtering branches by pattern (e.g., "spec/", "PROJ-", "ABC-"). If omitted, the script auto-detects branches containing ticket IDs.

2. Handle scan outcomes:
   - Non-zero exit → STOP and report the error. Do not generate a spec without a successful scan.
   - `NEIGHBORS_COUNT=0` → record explicitly and skip to Step 5. Even an empty result is evidence for future review.

3. For each neighbor returned, gather the maximum available context. Mark each neighbor with a **scan depth** flag:
   - **Deep**: `spec.md` + `plan.md` + `tasks.md` are available
   - **Medium**: `spec.md` + one of `plan.md`/`tasks.md`
   - **Shallow**: only `spec.md` exists (the neighbor hasn't planned yet)

   Shallow scans cannot rule out overlap reliably. For shallow neighbors, the default outcome of Step 4.7.4 is **FLAG with reason "shallow scan — cannot rule out"** unless the matrix in 4.7.2 produces zero "yes" rows with strong, code-grounded evidence.

---

#### Step 4.7.2: Conflict matrix (one row per neighbor, MANDATORY)

For every neighbor returned by the scan, fill in the matrix below. **An empty matrix or a row left blank is a workflow violation.** Each cell requires either a concrete answer or the literal string `unknown — shallow scan`.

```markdown
### Conflict Matrix — neighbor {branch-name}

Scan depth: deep | medium | shallow

| # | Dimension                            | This spec                          | Neighbor                            | Conflict? | Evidence |
|---|--------------------------------------|------------------------------------|-------------------------------------|-----------|----------|
| 1 | Files modified (paths)               | {list from Step 2}                 | {from neighbor's plan/tasks}        | yes/no    | {paths in common, or "disjoint"} |
| 2 | Entities / tables touched            | {entity names}                     | {entity names}                      | yes/no    | {name match, or "disjoint"} |
| 3 | Persistence hooks / external APIs    | {api names}                        | {api names}                         | yes/no    | {api match, or "disjoint"} |
| 4 | Protected areas affected             | {paths from protected-areas.md}    | {paths from protected-areas.md}     | yes/no    | {path match, or "disjoint"} |
| 5 | Pattern catalog IDs applied          | {pattern IDs}                      | {pattern IDs}                       | yes/no    | {ID match, or "disjoint"} |
| 6 | Glossary terms touched (canonical)   | {terms used in deliverables}       | {terms used in their deliverables}  | yes/no    | {term match, or "disjoint"} |
| 7 | Migrations / DDL / config files      | {migration/config file names}      | {migration/config file names}       | yes/no    | {file match, or "disjoint"} |
```

**Decision rule**:
- ≥1 row marked `yes` → this neighbor IS an overlap. Flag it, classify severity in 4.7.5, recommend action.
- All rows `no` with concrete evidence → "no overlap detected" is permitted. Justification per row required.
- Any cell `unknown — shallow scan` → outcome is **FLAG with reason "insufficient evidence"**. You cannot conclude "no overlap" with unknowns in the matrix.

---

#### Step 4.7.3: Apply disambiguation to the neighbor's terms

Run Step 2.5's disambiguation table against the neighbor's `spec.md` text, not just yours.

If the neighbor's spec says "create schema for orders" and yours says "create schema for ExampleEntity", resolve both sides:

- What does THEIR "schema" mean? (DDL / mapping / canonical persistence wiring / documentation)
- What does YOUR "schema" mean? (already resolved in Step 2.5)
- If both resolve to the same concrete deliverable category (e.g., both are "canonical persistence wiring"), that's row 5 (pattern overlap) regardless of whether the entities differ.

**Anti-pattern check**: Concluding "different entity, no conflict" without resolving both sides of "schema" / "create" / "API" / "fix" / "implement" / "update".

---

#### Step 4.7.4: Inverse verification on neighbor

For each neighbor where the preliminary conclusion from 4.7.2 is **no overlap**, run inverse verification (mirror Step 4.5):

1. State the preliminary conclusion:

   ```
   Conclusion: "Neighbor spec/PROJ-124 does not conflict with this spec
                because they touch different entities."
   ```

2. State the inverse question:

   ```
   "What evidence would prove this DOES conflict?"
   ```

3. Search for disproving evidence:
   - Same protected-area paths in `protected-areas.md`
   - Same pattern catalog ID applied
   - Same canonical example referenced (e.g., both use `CanonicalEntity.ext` as canonical)
   - Same migration sequence number range
   - Same DTO base class or shared interface

4. Search for indirect overlap:
   - Shared dependency: does the neighbor modify a class that yours imports?
   - Shared test fixture or test data
   - Same configuration key in the shared config file

5. If disproving evidence is found, revise to **overlap detected** before recording in Step 5.

**Rule**: A "no overlap" conclusion that didn't run inverse verification is invalid. State explicitly in the spec that inverse check was performed.

---

#### Step 4.7.5: Classify severity and recommend action

For each overlap detected, classify into one of three tiers:

| Tier | Trigger (matrix rows) | Recommended action |
|------|------------------------|---------------------|
| **HARD** | Row 1 (same file) or Row 7 (same migration) | Coordinate file ownership and merge order before `/plan`. One branch must rebase on the other. |
| **SOFT** | Row 2/3/4/5 (shared entity, API, protected area, or pattern) without shared file lines | Align approach in a 15-min sync. Document the shared interface contract before `/plan`. |
| **CONCEPTUAL** | Row 6 only (same glossary term, no other dimension overlaps) | Confirm divergent interpretation is intentional. Annotate both specs cross-referencing each other. |

---

#### Step 4.7.6: Record findings in spec.md

Use the structured block below in the spec output. This section is mandatory even when empty.

```markdown
## Parallel Specs

**Scan**: {timestamp} · **Active branches**: {N} · **Inverse verification**: performed

{If N=0:}
No other active branches with a ticket ID at scan time.

{If N>0, one block per neighbor:}

### Neighbor: spec/{ticket-id-X} ({author}, {time-since-commit})

**Scan depth**: deep | medium | shallow
**Outcome**: overlap detected (HARD/SOFT/CONCEPTUAL) | no overlap detected

**Conflict matrix**:

| # | Dimension | Conflict? | Evidence |
|---|---|---|---|
| 1 | Files modified                | yes/no | … |
| 2 | Entities / tables             | yes/no | … |
| 3 | Persistence hooks / APIs      | yes/no | … |
| 4 | Protected areas               | yes/no | … |
| 5 | Pattern catalog IDs           | yes/no | … |
| 6 | Glossary terms                | yes/no | … |
| 7 | Migrations / DDL / config     | yes/no | … |

**Disambiguation cross-check**: {summary — e.g., "their 'schema' resolves to DDL; ours resolves to canonical persistence wiring → row 5 = no"}

**Inverse verification**: {summary — e.g., "Searched for shared protected-area paths and pattern catalog IDs → none found"}

**Recommended action**: {from Step 4.7.5 table, or "none — disjoint work"}
```

### Step 5: Generate spec.md

Create the file at `docs/sdd/specs/{feature-id}/spec.md` using this template:

```markdown
# Spec: {Feature Name}

**Feature ID**: {ticket-id}
**Status**: Draft
**Priority**: {priority}
**Author**: —
**Created**: {date}
**Dependencies**: {dependencies or None}

---

## Problem Statement

{Based on code analysis from Step 2, NOT the ticket text. If the ticket description
diverges from what the code shows, state what the code shows.}

## Goal

{One or two sentences describing the desired end state.}

## Divergences with Ticket

{If Step 4 revealed that the ticket description is inaccurate, incomplete, or
ambiguous, document it here. If no divergences, state "None — ticket aligns with
code analysis." This section is mandatory.}

## Parallel Specs

{Insert the structured block from Step 4.7.6 here, including conflict matrix,
disambiguation cross-check, inverse verification summary, and recommended action
for each neighbor. This section is mandatory — even when N=0, the absence of
neighbors is useful evidence for future review.}

## Deliverables

{Exact list of files to be created or modified. For each file:}

### {file path}
- **Action**: Create | Modify
- **What changes**: {specific description of what will be added/changed}
- **Pattern reference**: {path:line of the canonical example to follow}

## Out of Scope

{Only exclude items that code analysis CONFIRMS do not need changes.
Never exclude something just because the ticket doesn't mention it.}

## Acceptance Criteria

{Verifiable criteria referencing specific files, annotations, methods, or configs.
Each criterion must be checkable by inspection or automated test.}

1. ...
2. ...

## Pattern References

{From pattern-catalog.md — which patterns apply and where the canonical
examples are in the codebase. Include file path and line number.}

## Compliance Notes

{Constitution principles that apply. Protected areas affected (if any).
Glossary terms used. Security or audit considerations.}

## Definition of Done

- [ ] All deliverables implemented
- [ ] All acceptance criteria verifiable
- [ ] No TODO comments in changed files
- [ ] Tests cover new/changed behavior
- [ ] Plan and tasks updated to reflect completion
```

### Step 6: Self-validation

Before presenting the spec to the user, verify:

1. Every file in "Deliverables" was identified during code analysis (Step 2)
2. Every item in "Out of Scope" was confirmed by code analysis, not assumed from ticket
3. Pattern references point to real files with real line numbers
4. Acceptance criteria are specific enough to verify (no vague statements)
5. "Divergences with Ticket" section is filled in honestly
6. "Parallel Specs" section is present and contains, for each neighbor:
   - A fully filled conflict matrix (no blank cells, no missing rows)
   - Disambiguation cross-check summary
   - Inverse-verification summary
   - Severity tier (if overlap) and recommended action
7. No neighbor was reported as "no overlap" without an inverse-verification statement

If any check fails, revise the spec before presenting.

### Step 7: Present for review

Present the generated spec to the user with:

- Summary of findings from code analysis
- Any divergences found between ticket and code
- Summary of the parallel specs scan: count of neighbors, count flagged at each severity tier (HARD/SOFT/CONCEPTUAL), and any neighbors flagged with "insufficient evidence"
- Confidence level (high / medium / low) with justification
- Open questions (if any)

Wait for user acceptance before proceeding to plan or implementation.

## Anti-patterns to avoid

- **Ticket-as-truth**: Translating ticket text directly into acceptance criteria without code analysis
- **Phantom out-of-scope**: Excluding entity/service/repository changes because the ticket doesn't mention them, when code analysis shows they need changes
- **Ambiguity pass-through**: Using the same vague language from the ticket in the spec instead of grounding it in specific files and patterns
- **Pattern blindness**: Not comparing against similar completed features in the codebase
- **Premature DDL**: Creating schema files when the actual need is entity-level wiring (or vice versa)
- **Skipping validation**: Proceeding to spec creation without running `/validate-ticket-quality` on ambiguous tickets
- **Confirmation bias**: Accepting initial interpretation without inverse verification
- **Infrastructure assumption**: Assuming infrastructure (persistence hooks, tables) doesn't exist without checking
- **Element blindness**: Not comparing canonical-pattern elements line-by-line with canonical examples
- **Parallel blindness**: Generating a spec without scanning other in-flight branches — leads to duplicated work or conflicting decisions on the same concept, surfaced late at PR time
- **Conflict-blindness**: Concluding "no overlap detected" without filling in the matrix in Step 4.7.2 and without running the inverse check in Step 4.7.4. Symptom: a one-line `no conceptual overlap detected` entry with no matrix and no evidence column
- **Shallow-scan complacency**: Treating a neighbor whose only artifact is `spec.md` as fully scanned. The neighbor hasn't planned yet — you don't know what files they will touch. Default to FLAG
- **Asymmetric disambiguation**: Running Step 2.5 only on this spec's ticket and reading the neighbor's `spec.md` literally. If "schema" is ambiguous in your ticket, it's ambiguous in theirs too
- **Neighbor-spec-as-truth**: Treating the neighbor's `spec.md` as ground truth for what their branch changes. That document is their interpretation of their ticket, with the same risk of divergence from code reality that this workflow is designed to prevent
- **Tier collapse**: Reporting all overlaps as "conceptual" because that tier has the lightest recommended action. HARD and SOFT exist precisely because their costs are different
- **Noun-only overlap**: Flagging neighbors as overlapping just because they share a noun (e.g., both mention "user") without checking semantic intent. The matrix prevents this — row 6 alone is CONCEPTUAL tier, not HARD

## Lessons Learned: PROJ-123 Case Study

**What went wrong**:

1. Ticket said "create schema" → interpreted as "create documentation"
2. No disambiguation of "schema" term
3. No check for existing persistence infrastructure for the entity
4. No line-by-line comparison with the canonical entity
5. Concluded "default persistence is appropriate" without inverse verification

**What should have happened**:

1. **Disambiguation**: "schema" flagged as ambiguous → check all meanings
2. **Infrastructure check**: Search for the `ExampleEntity` persistence hooks → found existing infrastructure
3. **Canonical diff**: Compare with `CanonicalEntity` → found missing canonical persistence wiring
4. **Inverse verification**: "If persistence hooks exist but aren't wired, ticket is about wiring" → CONFIRMED
5. **Correct conclusion**: Add the canonical persistence wiring to connect the entity to existing infrastructure

**Correct deliverable**: Modify `ExampleEntity.ext` to add the missing validation and wire it to the canonical persistence pattern

## Output

- `docs/sdd/specs/{feature-id}/spec.md` — the generated spec, including the mandatory **Parallel Specs** section with a full conflict matrix, disambiguation cross-check, and inverse-verification summary for every neighbor
- Console summary with: divergences, neighbor count, severity tier breakdown, neighbors flagged "insufficient evidence", confidence level, and open questions

---
description: Bootstrap a project constitution.md from product and compliance context. Produces docs/sdd/constitution.md via elicitation (not extraction).
auto_execution_mode: 1
---

# Workflow: /bootstrap-constitution

Produce `docs/sdd/constitution.md` — the authoritative project principles. Run BEFORE other bootstrap workflows; downstream artifacts reference the constitution.

## Why this workflow is different

Unlike `/bootstrap-glossary` and `/bootstrap-brownfield`, this workflow does NOT extract from code. The constitution comes from people — compliance officers, tech leads, product owners — not from existing implementation. Code reflects accumulated decisions; the constitution states the decisions.

Generating from training data alone produces generic principles the team will not internalize. **This workflow REQUIRES elicitation.**

## When to run

- New project adopting SDD for first time
- Existing project lacking constitution
- Existing constitution is stale, contradictory, or no longer reflects practice (re-run, replacing old)

## When NOT to run

- Constitution exists, current, aligned with practice → enrich manually
- Team has not aligned offline on principles → align FIRST, then run
- Solo project with no compliance posture → SDD overhead may exceed value

## Inputs needed (from elicitation, not files)

- Compliance posture (which frameworks apply)
- Non-negotiables (what must NEVER happen)
- Technical bias (architectural preferences)
- Approval / escalation paths
- Existing constitution (if updating)

## Workflow

### Step 1: Pre-flight

Verify:
- `docs/sdd/` exists; create if missing
- Read `AGENTS.md` for project context
- Read existing `architecture.md`, `tech-stack.md` if present
- Detect if `constitution.md` already exists

If exists and replacement not yet confirmed:
- **CHECKPOINT**: show diff intent (what would be replaced)
- WAIT for explicit confirmation
- Default if dismissed: do not proceed

### Step 2: Elicitation

Capture each section through dialogue. Surface soft checkpoint after each major section.

**Section A — Compliance and audit posture**:
- Which frameworks apply? (calibrate the project's `{compliance-profile}` — e.g., SOC2 Type I/II, ISO 27001, GDPR, HIPAA, PCI-DSS, ITAR, EAR, internal audit)
- Audit cycle?
- Past findings or near-misses informing current practice?

**Section B — Binding principles (non-negotiables)**:
- What MUST happen in every change? (e.g., "audit log writes are append-only", "no PII in logs", "tests precede implementation")
- What MUST NEVER happen? (e.g., "no production data in non-prod", "no hardcoded secrets")
- Mandatory approvals for which actions?

**Section C — Technical bias**:
- Layering preference (hexagonal, onion, vertical slice, layered)
- Sync vs async default
- Testing rigor (coverage, mutation, contract testing)
- Observability standards
- Database posture (migrations forward-only? rollback strategy?)

**Section D — Vocabulary and conventions ownership**:
- Who owns the glossary?
- Who owns the pattern catalog?
- How are amendments proposed and accepted?

**Section E — Reversibility and risk posture**:
- Risk classification (T-shirt sizes, RPN, custom)?
- Tolerance for irreversible operations?
- Feature-flag policy?

**Section F — Approval and escalation paths** (or import from `AGENTS.md`):
- Compliance question → who?
- Security/crypto change → who?
- Core domain / business-rule change → who?
- Export-control change → who?
- Migration or data integrity → who?

### Step 3: Structure

Compose to this skeleton (DO NOT extend with sections not listed):

```markdown
# Constitution: {project_name}

Effective: {ISO 8601 date}
Review cadence: {e.g., quarterly}
Owner: {role or team}

## Compliance posture
- Frameworks: ...
- Audit cycle: ...
- Inherited obligations: ...

## Binding principles
1. {Principle name} — {1-line statement}
   Rationale: {1-2 sentences}
2. ...

## Anti-principles (explicitly rejected)
1. {Statement of what is rejected and why it is tempting but wrong}

## Technical bias
- {Bias 1}: {value} — {why}

## Conflict resolution between principles
{How to resolve when two principles disagree.}

## Amendment process
{Concrete: who proposes, who reviews, who accepts, what cadence}

## Approval and escalation paths
{Table of concern → approval path}

## What lives elsewhere
- Domain vocabulary: docs/sdd/glossary.md
- Code patterns: docs/sdd/pattern-catalog.md
- Protected areas: docs/sdd/protected-areas.md
- Architecture: docs/sdd/architecture.md
```

### Step 4: Validate

Before writing, check:
- Every binding principle has 1-line statement AND rationale
- Anti-principles testable in code review (observable, not abstract)
- Approval paths name roles or teams, not individuals
- Amendment process concrete (who, how, frequency)
- Constitution does NOT duplicate content from glossary, pattern catalog, protected-areas
- Constitution does NOT exceed ~200 lines
- At least 5 binding principles present

If validation fails: do NOT write. Surface what's missing and re-elicit.

### Step 5: Write

Write to `docs/sdd/constitution.md`. Emit exactly:

```
Constitution written to docs/sdd/constitution.md
Binding principles: {N}
Anti-principles: {M}
Effective: {date}
Next: run /bootstrap-brownfield (produces glossary, pattern-catalog, protected-areas), OR enrich constitution manually before proceeding.
```

### Step 6: Surface checkpoint

After write, surface:
- What was produced (brief summary)
- Open questions identified during elicitation
- Recommended next workflow

WAIT for review before invoking other bootstrap workflows.

## Rules

<rules>
  <rule severity="block">
    NEVER write the constitution without elicitation. Generating from training data alone produces generic principles the team will not internalize.
  </rule>
  <rule severity="block">
    NEVER include vocabulary definitions in constitution. Those belong in glossary.md.
  </rule>
  <rule severity="block">
    NEVER include code patterns in constitution. Those belong in pattern-catalog.md.
  </rule>
  <rule severity="block">
    NEVER include protected-area entries in constitution. Those belong in protected-areas.md.
  </rule>
  <rule severity="warn">
    If elicitation reveals fewer than 5 binding principles, team is likely under-aligned. Recommend offline alignment workshop before completing.
  </rule>
  <rule severity="warn">
    If elicitation runs longer than 90 minutes without convergence, stop and reconvene asynchronously. Long live elicitation produces shallow consensus.
  </rule>
</rules>

[REVIEW-1: For a regulated `{compliance-profile}`, elicitation may benefit from the organization's internal compliance template references (e.g., SOC2 control mappings, ISO 27001 control IDs — calibrate per project).]

[REVIEW-2: 200-line cap is heuristic. If constitution naturally exceeds this, sections are likely smuggling content that belongs elsewhere.]

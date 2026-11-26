---
description: Extract and document coding conventions from codebase with focus on security, error handling, and compliance (data isolation). Produces docs/sdd/coding-conventions.md.
auto_execution_mode: 1
---

# Workflow: /bootstrap-coding-conventions

Extract and document coding conventions from the existing codebase, with emphasis on security standards, error handling patterns, and compliance requirements (data isolation / segregation). Output is `docs/sdd/coding-conventions.md` — a reference for contributors and AI agents to maintain consistency.

This workflow analyzes the codebase to extract de facto conventions, not prescribe ideal ones. It documents what the codebase actually does, allowing teams to decide whether to align or refactor.

## Why extract conventions (not just write them)

Writing conventions from training data or assumptions produces documents that don't match the codebase. Contributors ignore them because they're aspirational, not reflective. AI agents trained on aspirational conventions generate code that doesn't compile or violates existing patterns.

Extracting conventions from actual code produces a document that reflects reality. It surfaces inconsistencies (where the codebase doesn't follow its own conventions) and provides a baseline for conscious evolution.

## When to run

- After `/bootstrap-brownfield` completes
- When codebase undergoes major refactoring
- When new security/compliance requirements are introduced
- When team adopts new frameworks or libraries
- Before onboarding new developers or AI agents

## When NOT to run

- Before pattern catalog exists (conventions should reference patterns)
- During active feature development (conventions will drift)
- When codebase is in migration (wait for stabilization)

## Pre-flight

Verify:
- `docs/sdd/pattern-catalog.md` exists and ACCEPTED
- `docs/sdd/glossary.md` exists and ACCEPTED
- `docs/sdd/protected-areas.md` exists and ACCEPTED
- Codebase root identified
- Recent commit SHA captured

If `docs/sdd/coding-conventions.md` already exists:
- **CHECKPOINT**: show what would be replaced
- Offer per-section replacement
- WAIT for confirmation per section

## Workflow

### Step 1: Enumerate convention categories

Define the categories to extract:

1. **Security standards** — authentication, authorization, secrets management, input validation
2. **Error handling** — exception hierarchy, error responses, logging, recovery strategies
3. **Compliance (data isolation)** — data-segregation patterns, access boundaries, audit trail (calibrate to the project's `{compliance-profile}`; e.g., multi-tenant partitioning, PII segregation)
4. **Naming conventions** — domain terminology, module/package structure, class/method naming
5. **Structural conventions** — layering, dependency injection, concurrency/async patterns
6. **Annotation/decorator conventions** — the framework's persistence, DI, and validation markers
7. **Style conventions** — logging, formatting, imports
8. **Testing conventions** — test structure, naming, mocking

### Step 2: Extract security standards

Scan codebase for security-related patterns:

**Authentication & Authorization**:
- Find all authorization checks (`{framework}` guards/annotations/middleware)
- Identify security/identity configuration classes
- Extract role/permission patterns
- Document authentication flow

**Secrets management**:
- Find configuration classes with password/secret fields
- Identify externalized configuration patterns
- Document secret rotation practices (if any)
- Flag hardcoded secrets (anti-pattern to document)

**Input validation**:
- Find validation entry points (`{framework}` validation annotations/schemas)
- Extract validation patterns
- Document custom validators
- Identify input sanitization patterns

**Output encoding**:
- Find XSS prevention patterns
- Document response sanitization
- Identify secure serialization practices

**Probes for security patterns**:
- Authorization checks — method/route-level access control
- Role-based access markers
- Security/identity configuration classes
- Password/secret fields in config
- Input-validation markers (required/format/range constraints)
- Custom validator classes
- XSS prevention utilities

### Step 3: Extract error handling patterns

Scan codebase for error-related patterns:

**Exception hierarchy**:
- Find all custom exception/error classes
- Document inheritance structure
- Identify exception categories (business, validation, infrastructure)
- Extract error code patterns

**Error response format**:
- Find centralized error-handling components (global handlers / middleware)
- Extract response body structure
- Document HTTP status code mappings
- Identify error message patterns

**Logging patterns**:
- Find log statements in exception handlers
- Extract log level usage (error, warn, info)
- Document contextual information logged
- Identify stack trace handling

**Recovery strategies**:
- Find retry patterns
- Document circuit breaker usage
- Identify fallback mechanisms
- Extract transaction rollback patterns

**Probes for error handling**:
- Global exception handling components
- Custom exception/error classes
- Exception handler methods
- Error response DTOs
- Log statements in catch blocks
- Retry mechanisms
- Circuit breaker patterns

### Step 4: Extract compliance (data isolation) patterns

Scan codebase for data-segregation and compliance patterns. Calibrate the specific rule to the project's `{compliance-profile}` — the example below uses row-level access scoping as ONE illustration:

**Scope / partition identification**:
- Find scope-key extraction patterns (headers, tokens, context)
- Document scope-context propagation
- Identify scope-resolution mechanisms
- Extract scope-specific routing

**Data segregation**:
- Find scope-filtered queries (`WHERE partition_key = ?`)
- Identify schema-per-partition patterns
- Document row-level security
- Extract scope-scoped caching

**Audit trail**:
- Find audit field patterns (created_by, partition_key)
- Document audit population mechanisms
- Identify audit query patterns
- Extract immutable audit practices

**Cross-boundary access**:
- Find boundary checks
- Document cross-scope access prevention
- Identify isolation tests
- Extract data export controls

**Probes for data isolation**:
- Scope-key extraction from headers/tokens
- Logging/diagnostic context carrying scope information
- Repository methods with scope filtering
- Audit fields with scope context
- Authorization checks with scope constraints
- Scope-specific routing logic
- Schema-per-partition configuration

### Step 5: Extract other convention categories

**Naming conventions**:
- Use glossary.md for canonical domain terms
- Scan module/package structure for patterns
- Extract class naming patterns
- Document method naming conventions

**Structural conventions**:
- Reference pattern-catalog.md for architectural patterns
- Scan layering violations (controller → repository direct access)
- Document dependency injection patterns
- Extract concurrency/async programming conventions

**Annotation/decorator conventions**:
- Scan the framework's DI markers and their usage patterns
- Extract persistence annotation/decorator conventions
- Document configuration-marker patterns
- Identify validation annotation usage

**Style conventions**:
- Scan import ordering patterns
- Extract logging conventions
- Document formatting preferences
- Identify comment/documentation patterns

**Testing conventions**:
- Scan test package/module structure
- Extract test naming patterns
- Document mocking conventions
- Identify test data setup patterns

### Step 6: Format output

Generate `docs/sdd/coding-conventions.md` following this structure:

```markdown
# Coding Conventions: {Project Name}

Generated: {ISO 8601}
Codebase commit: {SHA}
Based on: pattern-catalog.md, glossary.md, protected-areas.md
Primary language: {primary-language} {version}
Framework: {framework} {version}

## Overview

{Brief description of convention extraction approach and purpose}

---

## Security Standards

### Authentication & Authorization

{Patterns extracted, examples, anti-patterns}

### Secrets Management

{Patterns extracted, examples, anti-patterns}

### Input Validation

{Patterns extracted, examples, anti-patterns}

### Output Encoding

{Patterns extracted, examples, anti-patterns}

---

## Error Handling

### Exception Hierarchy

{Patterns extracted, examples, anti-patterns}

### Error Response Format

{Patterns extracted, examples, anti-patterns}

### Logging Patterns

{Patterns extracted, examples, anti-patterns}

### Recovery Strategies

{Patterns extracted, examples, anti-patterns}

---

## Compliance (Data Isolation)

### Scope / Partition Identification

{Patterns extracted, examples, anti-patterns}

### Data Segregation

{Patterns extracted, examples, anti-patterns}

### Audit Trail

{Patterns extracted, examples, anti-patterns}

### Cross-Boundary Access

{Patterns extracted, examples, anti-patterns}

---

## Naming Conventions

{Domain terminology, module/package structure, class/method naming}

---

## Structural Conventions

{Layering, dependency injection, concurrency/async patterns}

---

## Annotation / Decorator Conventions

{Framework DI, persistence, and validation markers}

---

## Style Conventions

{Logging, formatting, imports}

---

## Testing Conventions

{Test structure, naming, mocking}

---

## Inconsistencies Found

{List of places where codebase doesn't follow documented conventions}

---

## When to Deviate

{Process for requesting convention changes}

---

## Generation Metadata

- Generated by: /bootstrap-coding-conventions
- Based on: pattern-catalog.md (commit {SHA}), glossary.md (commit {SHA}), protected-areas.md (commit {SHA})
- Examples source: docs/sdd/examples/ (commit {SHA})
- Generation timestamp: {ISO 8601}
```

### Step 7: Self-validate

Before finalizing, verify:
- All security patterns from protected-areas.md are reflected
- All error handling patterns are documented with examples
- Data isolation patterns are complete
- All naming conventions use canonical glossary terms
- Structural conventions reference pattern catalog
- All sections have at least one example
- Inconsistencies section is populated
- Generation metadata is complete

If any check fails: regenerate or fix manually. Do not commit partial validation.

### Step 8: Surface checkpoint

After self-validation passes:

```
Coding conventions written to docs/sdd/coding-conventions.md
Categories covered: {N}
Inconsistencies found: {M}
Security patterns: {X}
Error handling patterns: {Y}
Data isolation patterns: {Z}

Recommended next:
  - Review inconsistencies section for refactoring opportunities
  - Review security standards against compliance requirements
  - Review data isolation patterns with security team
  - ACCEPT conventions before using for onboarding or AI agent prompts
```

WAIT for review acceptance before treating conventions as authoritative.

## Rules

<rules>
  <rule severity="block">
    NEVER document a convention that doesn't exist in the codebase. This is extraction, not prescription.
  </rule>
  <rule severity="block">
    NEVER skip security standards extraction. This is a required category for any regulated `{compliance-profile}`.
  </rule>
  <rule severity="block">
    NEVER skip data isolation extraction when the project's `{compliance-profile}` requires segregation.
  </rule>
  <rule severity="block">
    NEVER use non-canonical glossary terms in naming conventions. Must align with glossary.md.
  </rule>
  <rule severity="warn">
    If > 20% of codebase violates documented convention, flag as "inconsistent" rather than documenting as convention.
  </rule>
  <rule severity="warn">
    If security patterns are absent where protected-areas.md indicates they should exist, flag as compliance gap.
  </rule>
  <rule severity="warn">
    If data isolation patterns are absent in a codebase whose `{compliance-profile}` requires segregation, flag as compliance risk.
  </rule>
</rules>

## Calibration notes

[REVIEW-1: Security standards category is mandatory for any regulated `{compliance-profile}`. Projects outside a regulated domain may relax this.]

[REVIEW-2: Data isolation category assumes a segregation requirement (e.g., multi-tenant architecture). Single-tenant or non-segregated projects may omit or replace it with the project's actual data-protection rule.]

[REVIEW-3: "Inconsistencies found" section is critical. It surfaces where codebase doesn't follow its own conventions, enabling conscious refactoring decisions.]

[REVIEW-4: This workflow should be re-run after major framework upgrades (e.g., a major `{framework}` version bump) as conventions may change.]

[REVIEW-5: Consider adding "Performance conventions" category if codebase has significant performance requirements (caching, async, batch processing).]

# Anti-patterns: What to Flag, What to Ignore

Goal is signal, not exhaustive linting.

## Always flag (anti-patterns to surface)

### Persistence anti-patterns
- **Raw low-level data access bypassing the ORM** when the project standardized on the ORM/repository abstraction
- **N+1 queries** detectable via missing fetch joins on to-many associations
- **Data-session/context leakage** outside declared transaction boundaries
- **Hard-coded query strings** outside the sanctioned query mechanism
- **Missing optimistic-lock/version field** on entities subject to concurrent updates
- **Soft-delete inconsistency** — some entities soft-delete, others hard-delete with no rule

### API anti-patterns
- **Entities returned directly** as API responses (should be DTOs)
- **HTTP verb misuse** (GET with side effects, POST for retrieval)
- **Inconsistent error envelope** across controllers
- **Missing input validation** on request-body parameters with constraints
- **HTTP 200 with error payload** in body
- **Status codes hardcoded as integers** instead of named status constants

### Security anti-patterns ⚠️ HIGH PRIORITY
- **Authorization guard missing** on controller methods that mutate state
- **PII logged in plaintext** (User, Customer, Email, Phone, SSN, TaxId fields)
- **Query string concatenation** with user input — ALWAYS critical
- **Missing CSRF protection** on state-changing endpoints in stateful APIs
- **Authentication tokens in URL query parameters**
- **Audit log gaps** — mutating ops without audit log entry
- **Hardcoded credentials or keys** — any occurrence is critical
- **Disabled security features** in production profile (e.g., CSRF protection turned off)
- **Weak cryptography** (MD5 for passwords, DES, ECB mode, hardcoded IVs)

### Domain-specific anti-patterns 🆕
- **Core domain-decision logic in controllers** (should be in a dedicated evaluator/service)
- **Domain mappings hard-coded in business logic** (should be data-driven)
- **Domain decisions not logged** (audit trail required for read AND write, where applicable)
- **Cache without invalidation hooks** when the underlying domain state changes upstream
- **Synchronous external calls during domain evaluation** on hot paths
- **String comparison for domain-key matching without normalization**
- **Transient domain state in mutable fields** instead of immutable event log
- **Composite/derived state recomputed on every read** instead of materialized once
- **A required domain validation skipped in any code path**
- **Scope/partition key inferred rather than asserted** in domain queries

[REVIEW-9: Add project-domain-specific anti-patterns observed during first run. Likely candidates: domain-schema violations, audit retention period mismatches, region-specific bypass risks.]

### Cross-cutting anti-patterns
- **Logger created per-method** instead of class-level constant
- **Catch-all exception handlers swallowing stack traces** (logging only the message)
- **Manual transaction demarcation** when a declarative transaction marker would suffice
- **Repeated try-catch boilerplate** instead of a common interceptor/handler
- **Hardcoded timeouts and retries** instead of config-driven
- **Print statements** (raw stdout writes) in production code
- **TODO/FIXME comments older than 6 months** without ticket reference

## Always ignore (style differences)

These are stylistic; even high-frequency conventions here are noise.

- Field-injection vs constructor-injection (flag only if project STANDARD is constructor)
- Generated accessors vs explicit getters/setters
- Tab vs space indentation (formatter responsibility)
- Import ordering (formatter responsibility)
- Variable naming style in tests
- Explicit vs implicit dependency-injection annotations on single-constructor classes
- Method ordering within class
- Brace style (K&R vs Allman)

## Conditionally flag (depends on project posture)

Flag ONLY if project has stated position in `constitution.md` or `coding-conventions.md`:

- **Field injection** — flag if standard is constructor injection
- **Mutable DTOs** — flag if project favors immutable value types
- **Synchronous I/O on web threads** — flag if project has async/reactive standard
- **Multiple transaction propagation modes** — flag if standardized on the default only
- **Mixed nullable-return conventions** — flag if project mandates an explicit optional type for nullable returns
- **Type-inference keyword usage** — flag based on project's style guide

## Detection heuristics

For each anti-pattern, define:
1. **Signature** — regex/AST concrete enough to find it
2. **Negation** — what makes the same construct NOT an anti-pattern in context
3. **Fix suggestion** — 1-line guidance

### Example: "PII in logs"

```
Trigger:
  log.{trace|debug|info|warn|error}(...) call where args contain
  a field typed as: {User, Customer, Account*, *Personal*, *Identity*, *Pii*, Email, Phone, SSN, TaxId}
  AND call does NOT use redaction wrapper

Negation:
  - Argument wrapped with PiiRedactor.redact(...)
  - Field annotated with the project's log-redaction marker
  - Log call in test code

Fix:
  "Wrap with PiiRedactor.redact(...) or annotate field with the log-redaction marker"
```

### Example: "Domain-decision logic in controllers"

```
Trigger:
  Class marked as a controller/request handler contains:
    - if/else trees referencing core-domain concepts (state, tier, category, plan)
    - calls to the domain evaluator/resolver INLINE in controller methods

Negation:
  - Controller delegates to a service that returns a decision
  - Check is a simple declarative guard (e.g., an authorization annotation)

Fix:
  "Extract evaluation to a dedicated ExampleService. Controller calls
   exampleService.canAccess(user, feature) and reacts to the result."
```

[REVIEW-10: Heuristics need calibration during first run. Expect 20-30% false positives initially; tune over 2-3 iterations. False negatives worse than false positives in security categories — bias toward flagging.]

## Severity rubric

- **critical**: security/data-integrity gap, fix in next sprint or sooner
- **high**: design flaw with operational impact (performance, reliability)
- **medium**: tech debt, fix when touching the area
- **low**: style/clarity concern, fix opportunistically

Default for security/audit/data-integrity: **critical** unless explicitly downgraded with rationale.

# Pattern Categories

This file defines the 6 canonical categories. Every pattern in the output catalog MUST map to exactly ONE category. No invented categories.

## Category 1: Architectural Patterns

**Coverage**: Layering conventions (controller → service → repository); module decomposition (hexagonal, onion, vertical slices); dependency direction rules; bounded context boundaries; facade/orchestration vs granular services.

**Probes**:
- Are services stateless? Constructor-injected dependencies?
- Is there a consistent split between domain models and persistence entities?
- Is there a facade layer composing finer-grained services?
- Do controllers ever import repositories directly (layering violation)?

**Frequency expectation**: 70-80% of relevant files

**Source files**: `service/*Service.ext`, `controller/*Controller.ext`, `config/*Configuration.ext`

[REVIEW-3: Verify clean separation between core-domain services and infrastructure services. The project's internal architecture standards may dictate specific layering.]

## Category 2: Persistence Patterns

**Coverage**: Entity conventions; repository method patterns; transaction boundaries (transaction-marker placement, propagation, isolation); connection/datasource management; audit columns; soft-delete vs hard-delete.

**Probes**:
- Optimistic vs pessimistic locking
- ID generation: sequence, identity, UUID, business key
- N+1 prevention via fetch joins or an entity-graph mechanism
- Are entities sealed? Separate persistence model from domain model?

**Frequency expectation**: 80-90% of entity/repository files

**Source files**: `repository/*Repository.ext`, `entity/*.ext`, `model/*.ext`, `db/migration/*`

## Category 3: API Contract Patterns

**Coverage**: API URL conventions; DTO design (records, builders, immutability); validation; versioning strategy; error response shape; pagination convention.

**Probes**:
- Are entities ever returned directly (anti-pattern) or always wrapped in DTOs?
- Single global error-handling advice/interceptor?
- Hypermedia/HATEOAS usage: present, absent, mixed?
- API-schema annotation consistency: complete, partial, absent?

**Frequency expectation**: 75-85% of controller files

**Source files**: `controller/*Controller.ext`, `dto/*.ext`, `api/*.ext`, `resource/*.ext`

## Category 4: Cross-cutting Patterns

**Coverage**: Logging convention (structured logs, correlation IDs); metrics emission; exception handling; caching layers; async processing; feature flags.

**Probes**:
- Is correlation/trace ID propagated through async boundaries?
- Are exceptions translated at a single boundary or scattered?
- Cache eviction strategy: time-based, event-based, manual?
- Circuit breaker pattern for external calls?

**Frequency expectation**: 60-75% of files (varies legitimately by concern)

[REVIEW-4: Cross-cutting is the noisiest category — many concerns are legitimately optional. Be conservative: only canonize structural patterns, not stylistic.]

## Category 5: Security / Audit / Data-Integrity Patterns ⚠️ CRITICAL

**Coverage**: Authentication/authorization; audit logging (who/what/when); sensitive data handling (PII, encryption); input sanitization; scope/partition isolation; data retention compliance; cryptographic key handling.

**Frequency expectation**: **98% — high-compliance rigor**

**Why 98%** (full version in `frequency-thresholds.md`):
A security pattern at 95% means 5% of files have gaps. For audit and data-integrity, 5% gaps create compliance failures under a high-compliance profile (`{compliance-profile}` — e.g., SOC2, ISO 27001, GDPR). At 98%, the 2% gap is manageable for manual remediation.

**If candidate < 98% of relevant files**:
- Do NOT canonize as pattern in main catalog
- Move to "Critical Inconsistencies" section
- Annotate: "Found in X% of files — below 98% threshold for canonization"
- Treat as compliance gap, not as convention

**Source files**: `security/**`, `config/SecurityConfig.ext`, `audit/**`, ALL controllers (auth annotations), ALL entities containing PII.

**Probes**:
- Every sensitive-data mutation logged with actor, timestamp, before/after?
- Every sensitive read logged for usage/telemetry compliance?
- Encryption-at-rest annotations present on all PII-bearing entities?
- Scope/partition isolation across customer/organization boundaries?

[REVIEW-5: Validate that the 98% threshold applies specifically to sensitive-data-handling code paths, not just generic auth on health-check endpoints. Denominator definition matters more than percentage.]

## Category 6: Domain-Specific Patterns 🆕

**Coverage**: The project's core-domain decision logic (rule engines, decision trees, policy services); domain-key-to-feature mapping; domain-state caching (TTL, invalidation); domain audit trails (immutable event logs); composite domain resolution (parent/child, bundles); transient/grace-state handling; geographic/regulatory restrictions; domain-input validation; provisioning/lifecycle workflows.

**Why a separate category**:
The core business domain is the highest-value logic in the project. Treating it as "just business logic" causes AI agents to apply generic patterns when the domain demands specific patterns (decision-engine + immutable event log + cached resolver with invalidation hooks).

**Frequency expectation**: 80-95% within `domain_scope`; **N/A outside scope** — do not extrapolate.

**Source files**: the project's core-domain packages (e.g., `{domain}/**`), plus `audit/**` (only if domain audits flow through the generic audit module).

**Sub-pattern probes**:
1. Where does domain evaluation happen? (Service? Domain object? External rule engine? Policy DSL?)
2. Is evaluation logic isolated from API/persistence concerns?
3. Are domain decisions logged immutably? With what schema?
4. How are composite / parent-child domain objects resolved? Recursion? Flattening?
5. Is there a feature-flag layer between domain state and feature exposure?
6. How is cache invalidation triggered when domain state changes?
7. Are domain-input validations done at every request, or cached after first validation?
8. Separation between "domain check" (read) and "domain consumption" (mutating)?

[REVIEW-6: This category may justify a dedicated sub-skill (`analyze-<domain>-domain`) if the depth required exceeds what fits here. Decide after first run. If > 8 patterns canonize here, split into a sub-skill.]

## Cross-category guidance

**When a file fits multiple categories**:
1. Always start with Architectural classification
2. Then check if Security/Audit OR Domain-specific applies (these dominate — if applicable, override)
3. Cross-cutting and API are last resorts

**When a file fits NONE**:
- Likely it is infrastructure (config, bootstrap, util)
- Mark as "uncategorized" — do NOT force-fit
- If > 10% uncategorized, taxonomy needs revision (escalate, do not write output)

**When categorization is ambiguous**:
- Pick the category where the file's PRIMARY purpose lives
- Note the secondary category in pattern entry's metadata

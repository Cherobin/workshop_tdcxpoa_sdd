# Term Sources

In priority order. Higher priority = higher signal-to-noise.

## Priority 1: Class and interface names

Highest signal. `ExampleEvaluator` is almost certainly carrying domain terminology.

**Where**: All source files under the main source tree. Especially `*Service`, `*Manager`, `*Resolver`, `*Evaluator`, `*Validator`, `*Processor`. Entity/model classes. Enum classes.

**Extraction rule**:
- CamelCase-split into words
- Strip framework suffixes: Service, Repository, Controller, Configuration, Manager (when no domain prefix)
- Remaining word(s) are candidates

**Examples**:
- `AccountRecordResolver` → "Account", "Record"
- `IdentifierMapper` → "Identifier"
- `AuditTrailService` → "Audit Trail", "Audit"
- `RetentionWindowCalculator` → "Retention Window"

## Priority 2: Public method names (verb + noun)

Method names encode domain operations.

**Where**: Public methods on service-layer classes; methods on domain objects; repository methods with descriptive custom names.

**Extraction rule**:
- Identify verb-noun structure: `approveRecord`, `activateAccount`, `archiveRecord`
- Noun is candidate; verb may indicate operation worth glossing
- Excluded: getX, setX, isX, hasX (accessor noise)

## Priority 3: Doc-comment prose

Doc comments are gold — devs explain what something means in domain terms.

**Where**: Doc-comment blocks (`/** ... */` or equivalent) on classes/methods/fields; parameter/return/throws docs; package/module docs; README/architecture docs.

**Extraction rule**:
- Extract noun phrases from prose
- Cross-reference with code names → boost score
- Terms in doc comments but NOT in code names still valid (background concepts)

## Priority 4: Enum values

Domain vocabulary as closed set.

**Where**: All `enum` declarations. UPPER_SNAKE_CASE → title case.

**Examples**:
- `enum RecordType { STANDARD, RECURRING, DRAFT, ARCHIVED }` → "Record Type", "Standard", "Recurring", "Draft", "Archived"
- `enum RecordStatus { ACTIVE, SUSPENDED, EXPIRED, REVOKED }` → "Record Status", "Active", "Suspended", "Expired", "Revoked"

## Priority 5: String constants and message keys

**Where**: String constant declarations; message bundle keys; validation messages; error code constants.

**Extraction rule**: Extract noun phrases from message values. Be conservative — many strings are technical, not domain.

## Priority 6: Configuration property names

**Where**: Application configuration files; config-binding classes/annotations.

**Examples**:
- `{domain}.cache.ttl-seconds` → "Cache TTL"
- `record.retention-window.days` → "Record", "Retention Window"
- `identifier.bundle.resolution-strategy` → "Identifier", "Bundle"

## Priority 7: Database schema (column and table names)

**Where**: Table/column mappings (schema annotations or ORM mappings); schema migration files; DDL files.

**Extraction rule**: snake_case → space-separated → title case. Cross-reference with entity/model names → boost score.

## Exclusion rules (framework noise)

Always exclude as standalone terms:

**App / DI framework**: framework core types, beans, components, configuration classes, contexts, injection/qualifier/profile annotations

**Persistence / ORM**: ORM session and entity-manager types, query builders, generic Entity/Transaction/Persistence types

**Serialization**: object mappers, serializers, deserializers, generic JSON/XML types

**HTTP/REST**: HTTP, REST, Request (raw), Response (raw), Endpoint (raw), HTTP client types

**Generic infra**: Manager (no domain prefix), Helper, Util, Utils, Wrapper (no domain prefix), Adapter (no domain prefix), Factory (no domain prefix)

**Test**: Test, Mock, Stub, Fake, Fixture, Builder (test-only)

**However: include when prefixed with domain term**:
- "Order Service" → keep
- "Record Repository" → keep
- "Account Cache" → keep
- "Identifier Builder" → keep

## Domain-hint vocabulary boost

When a `domain_hint` (and optional `seed_terms`) is provided, boost candidates matching the domain's known vocabulary. Group boosted terms into buckets such as:

**Core terms (must canonize if present)**: the domain's primary concepts, supplied per project via `domain_hint` / `seed_terms`.

**Common related terms**: secondary concepts orbiting the core (e.g., lifecycle states, sub-components, periods, tiers, quotas, usage/consumption, audit trail).

**Lifecycle verbs**: Create, Approve, Activate, Deactivate, Renew, Cancel, Suspend, Reinstate, Expire, Revoke, Validate, Archive.

**Roles/Identities**: Customer, Tenant, Account, Organization, User, Partner, End User.

**Compliance/Audit**: Audit Trail, Compliance Event, Retention Period, Effective Date, Expiration Date, Termination, Suspension Reason.

[REVIEW-4: Vocabulary list is a starter. After the first run on a project's codebase, expand with domain-specific terms (e.g., schema names, regional terms, internal product names).]

## Frequency thresholds

Candidate must appear in at least:
- **3 distinct files** (preferred path), OR
- **1 file + 1 doc comment + 1 config/string reference** (alternate path)

Below threshold: too rare to canonize. Note in metadata: "Term {X} considered but below threshold ({N} references)."

For domain-hint-matched terms (e.g., a declared core term when a hint is set):
- Threshold relaxed to 2 distinct files
- Documented in glossary metadata

## Confidence ratings

| References found | Confidence |
|---|---|
| ≥ 20 | high |
| 5-19 | medium |
| 3-4 | low (canonized but flagged) |
| < 3 (hint-matched) | low (canonized, flagged, "low corpus support" note) |

Low confidence MUST be labeled in glossary entry. May be promoted in subsequent runs.

[REVIEW-5: For a domain_hint run, verify hint-matched terms with corpus support of 2 are actually in use as domain concepts and not legacy class names. Manual review for first run.]

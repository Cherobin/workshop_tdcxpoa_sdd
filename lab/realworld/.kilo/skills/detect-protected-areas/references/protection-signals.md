# Protection Signals

Categorized by signal strength and source.

> Signals below use JVM-flavored examples in places purely as illustration. They are not a
> mandated stack — add the equivalent signals for your `{primary-language}`/`{framework}`
> during calibration (see the REVIEW markers).

## Signal strength tiers

**Strong signals** (any one sufficient for medium confidence):
- Custom protection annotations (@Protected, @AuditRequired, @SecurityCritical, @ExportControlled)
- File paths matching protected-area conventions (security/, audit/, crypto/, payment/, regulated/)
- Direct cryptographic primitives (crypto libraries, signature/HMAC)
- Audit log write operations (append-only, immutable event sinks)
- Secret/token/key generation, signing, and validation logic
- Money/currency calculations with regulatory implications

**Medium signals** (combine ≥2 for medium; ≥3 for high):
- Imports of security libraries (auth frameworks, JWT, OAuth)
- Method names: encrypt, decrypt, sign, verify, hash, validate, audit, authorize
- Classes implementing security interfaces (auth providers, user-details services)
- Database migrations modifying audit/financial/credential tables
- Configuration of security beans, CSRF, CORS, auth chains

**Weak signals** (combine ≥3 for medium; alone → low):
- Comment markers (// PROTECTED, // DO-NOT-MODIFY, // SECURITY, // COMPLIANCE)
- Doc references to compliance docs (@see SOC2, @see audit-spec)
- Class/package naming: Audit*, Encrypt*, Sign*, Validate*, Auth*, Credential*
- Property names: secret, key, credential, token, audit
- Test classes: PenetrationTest, SecurityTest

## Path-based signals

**Strong** (auto-flag with high confidence):
```
**/security/**
**/crypto/**
**/audit/**
**/secrets/**
**/authz/**
**/payment/**
**/billing/**
**/auth/**
**/regulated/**
**/compliance/**
```

**Medium**:
```
**/accounts/**
**/orders/**
**/workflow/**
**/migration/**
**/db/migration/**
**/config/security*
```

**Weak** (require corroborating signals):
```
**/admin/**
**/internal/**
**/private/**
```

## Annotation / decorator-based signals

**Project-custom (strong)**:
```
@Protected
@SecurityCritical
@AuditRequired
@ExportControlled
@Sensitive
@DoNotModify
@ComplianceCritical
@PiiHandler
```

**Access-control (medium)** — protected when guarding sensitive ops:
```
@PreAuthorize
@PostAuthorize
@Secured
@RolesAllowed
@EnableWebSecurity
@EnableGlobalMethodSecurity
```

**Validation/audit (medium)**:
```
@Auditable
@Audited (ORM audit/history module)
@Validated (when guarding security inputs)
```

[REVIEW-5: Add project-internal annotations/decorators during first run. Likely candidates: @OrgAudit, @SecretHandler, @RegionGated.]

## Import-based signals

**Strong (cryptographic primitives)** — examples; map to your language's crypto stdlib/libs:
```
crypto / cipher / message-digest / HMAC primitives
security / keystore APIs
JWT / JOSE libraries
OAuth2 client/server libraries
```

**Medium**:
```
general-purpose security frameworks
auth/session libraries
```

**Weak (corroborating only)**:
```
UUID generation (when used for tokens)
secure random sources
```

## Behavior-based signals

**Strong (method calls)**:
- Cryptographic hash construction (message-digest APIs)
- Encryption (cipher APIs)
- HMAC construction
- Digital signature construction
- Calls to audit log write methods (project-specific)
- Token/secret parsing and validation logic

**Medium**:
- Password hashing (bcrypt, Argon2, scrypt)
- JWT operations (parse, sign, verify)
- Permission checks before mutating operations
- Access-scope / row-level isolation enforcement

**Weak**:
- String concatenation with user input near security keywords
- Try-catch blocks around security operations

## Comment marker signals

Recognized markers (case-insensitive):
```
// PROTECTED
// SECURITY-CRITICAL
// DO-NOT-MODIFY
// COMPLIANCE
// AUDIT
// EXPORT-CONTROLLED
// REGULATED
// BUSINESS-CRITICAL
/* PROTECTED: ... */
/* SOC2: ... */
/* ISO 27001: ... */
```

When checked-in, these are STRONG signals.

[REVIEW-6: Recommend establishing project-wide marker conventions via constitution if not already standard in your org. Standardized markers improve detection precision dramatically.]

## Documentation signals

In doc comments (JavaDoc / KDoc / docstrings / JSDoc):
- `@see` references to compliance documents
- notes mentioning regulatory frameworks
- Mention of: SOC2, ISO 27001, GDPR, ITAR, PCI-DSS, HIPAA
- Cross-references to security review tickets

## Confidence rubric

| Configuration | Confidence |
|---|---|
| Any path match in strong list | high |
| ≥3 signals total | high |
| 2 signals (any combo with ≥1 medium+) | medium |
| 2 weak signals only | low |
| 1 strong signal | medium |
| 1 medium signal | low |
| 1 weak signal | low |

## Categories

### Category 1: Compliance & Audit

Code satisfying regulatory or contractual compliance. Modifications without compliance review can create audit findings.

**Typical content**: Audit log write paths (append-only, immutable); compliance event emission; retention policy enforcement; regulatory report generation; consent/privacy logic (GDPR).

**Signals**: Path `audit/`, `compliance/`; annotations @AuditRequired, @Auditable; imports of an ORM audit/history module; comments mentioning SOC2, ISO 27001, GDPR.

### Category 2: Security & Cryptography

Code implementing or directly using security primitives. Subtle modifications create vulnerabilities invisible to functional testing.

**Typical content**: Authentication and session management; authorization decision points; cryptographic operations; secrets management; token issuance and validation.

**Signals**: Path `security/`, `crypto/`, `auth/`; imports of crypto/security/JWT/OAuth libraries; access-control annotations guarding sensitive ops; cryptographic primitive calls.

### Category 3: Business-Critical Logic

Code whose incorrect behavior creates direct business or revenue impact. For example: payment enforcement, pricing, and quota logic.

**Typical content**: Access/eligibility evaluation and enforcement; catalog/product resolution and composition; pricing calculations; quota and usage tracking; trial/grace period state machines.

**Signals**: Path `pricing/`, `billing/`, `quota/`; domain terms in class names (EligibilityEvaluator, CatalogResolver, PricingCalculator); reference to glossary terms.

### Category 4: Data Integrity

Code where errors compromise data correctness or consistency, often irreversibly.

**Typical content**: Database migrations (DDL, data backfills); money/currency arithmetic; transactional boundaries on critical operations; append-only log writers; idempotency-key handling.

**Signals**: Path `migration/`, `db/migration/`; database schema/DDL files; migration-tool imports (Flyway, Liquibase, etc.); fixed-precision decimal arithmetic; method names migrate, backfill, reconcile, recompute.

### Category 5: Export Control & Regulatory

Code subject to export controls (ITAR, EAR), regional restrictions, industry regulations.

**Typical content**: Region-specific feature/access gating; cryptographic strength configuration (export-grade vs full); country/region detection and enforcement; sanctioned-entity screening.

**Signals**: Annotations @ExportControlled; path `regulated/`, `region/`; behavior country-code checks; comment markers mentioning ITAR, EAR, sanctioned countries.

[REVIEW-7: Validate which regions/features have export-control restrictions. Highly org-internal — manual configuration likely required.]

### Category 6: External Contract

Code at integration boundaries where the contract is binding (SLA, API, data format) and changes affect external systems or partners.

**Typical content**: Public API endpoints (versioned); webhook payload formats; event schemas for downstream consumers; file format readers/writers for partner integration; third-party API client adapters.

**Signals**: Annotations @PublicApi, @ApiContract; path `api/v1/`, `api/v2/`, `webhook/`, `integration/`; behavior schema validation against external contract files; documentation references to API specs.

## Multi-category areas

A single file commonly fits multiple categories:
- Credential/token validator: Security & Cryptography + Business-Critical
- Audit log writer: Compliance & Audit + Data Integrity
- Region-gated catalog resolver: Business-Critical + Export Control
- Public account-status endpoint: Business-Critical + External Contract

When multi-category, the area inherits action policies from ALL its categories. The merged policy is the strictest across categories.

## False positive guidance

Common false positives:
- Test fixtures in `test/` containing dummy keys (still flag, low confidence)
- Documentation generators mentioning "security" in their own doc comments
- Logging frameworks with "audit" in package names but logging app events, not compliance audits
- Framework auto-configuration scaffolding

When a false positive is identified, document it in the `custom_signal_file` exclusion list rather than adjusting global signals.

[REVIEW-8: Maintain a project-specific false-positive registry over time. After 2-3 runs, this file should encode codebase-specific calibration.]

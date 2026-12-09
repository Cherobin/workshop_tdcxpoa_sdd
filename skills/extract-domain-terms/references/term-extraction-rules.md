# Term Extraction Rules

Rules for identifying and extracting domain terms from codebase.

## What Qualifies as Domain Term

**Include**:
- Business concepts (core nouns of the project's domain)
- Domain entities (persistent model/entity classes)
- Key value objects (Money, Duration, Status)
- Business processes (verbs/processes such as Approve, Activate, Renew)
- Domain-specific enums (e.g., a status or type enumeration)

**Exclude**:
- Technical infrastructure (Repository, Service, Controller)
- Framework/library classes (web framework, ORM, DI container)
- Generic utilities (StringUtils, DateUtils)
- Test fixtures (Mock, Builder, Stub)

## Extraction Heuristics

### 1. Entity Class Names
- All persistent entity/model classes → domain terms
- Weight: HIGH confidence

### 2. Package/Module Names
- Packages under domain/ or model/ → scan for terms
- Weight: MEDIUM confidence

### 3. Method Names
- Business methods (e.g., createOrder, validateRecord) → extract nouns
- Weight: MEDIUM confidence

### 4. Field Names in Entities
- Non-technical fields → potential terms
- Weight: LOW confidence (needs validation)

## Frequency Thresholds

- **Core term**: appears in 10+ files
- **Important term**: appears in 5-9 files
- **Candidate term**: appears in 3-4 files
- **Noise**: appears in 1-2 files (exclude unless a persistent entity/model class)

## Canonical Name Selection

When multiple names for same concept:
1. Use the persistent entity/model class name if one exists
2. Use most frequent variant
3. Prefer singular over plural
4. Document aliases in glossary

## Cross-Project Terms

Terms appearing in 3+ projects → promote to shared/glossary.md

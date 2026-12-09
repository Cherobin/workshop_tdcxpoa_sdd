# Self-Validation Checklist: extract-domain-terms

Run ALL checks before writing `glossary.md`. If ANY fails, fix and re-run.

## Section 1: Term Quality

- [ ] Every term has: name, definition, related terms
- [ ] No technical infrastructure terms (Repository, Service, Controller)
- [ ] No framework/library classes (web framework, ORM, serialization libraries)
- [ ] Definitions are business-focused, not implementation-focused

## Section 2: Evidence

- [ ] Every core term cites occurrence count (e.g., "2,500+ references")
- [ ] Frequency data matches actual code scan
- [ ] Persistent entity/model classes all included as domain terms

## Section 3: Canonical Names

- [ ] One canonical name per concept
- [ ] Aliases documented (e.g., "Aliases: Contract, Agreement")
- [ ] Singular form preferred over plural
- [ ] Consistent with existing shared/glossary.md

## Section 4: Relationships

- [ ] Related terms cross-referenced
- [ ] No circular definitions
- [ ] Hierarchies clear (e.g., Parent → Child → Identifier)

## Section 5: Completeness

- [ ] All persistent entity/model classes included
- [ ] Top 10 most frequent business terms included
- [ ] Domain-specific enums documented
- [ ] Reference to shared/glossary.md included

## Section 6: Format

- [ ] Markdown formatting correct
- [ ] Alphabetical or logical grouping
- [ ] Metadata header present (project, generated date, confidence)

---

**Cost of poor glossary**: AI invents new terms, team uses inconsistent vocabulary.

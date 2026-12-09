---
name: extract-domain-terms
description: Extracts domain-specific terminology from a brownfield codebase. Calibrated per project via an optional domain hint (e.g., a business domain and its core concepts). Outputs glossary.md with canonical terms, aliases, definitions, source references.
---

# Skill: extract-domain-terms

## When to use

<use_when>
- Bootstrapping SDD on existing codebase lacking written glossary
- AI agents generating code with inconsistent terminology
- Onboarding new contributors needing project vocabulary
- Preparing input for downstream SDD artifacts
- Codebase has rich domain terminology
</use_when>

<do_not_use_when>
- Greenfield codebase → bootstrap glossary from product docs instead
- Generic infrastructure with no business domain
- Authoritative glossary already current → enrich manually
- You only need code patterns → use `analyze-codebase-patterns`
- You need protected/sensitive areas → use `detect-protected-areas`
</do_not_use_when>

## Inputs

<inputs_to_consult>
  <input name="codebase_root" required="true">Absolute path to codebase root</input>
  <input name="domain_hint" required="false" default="generic">
    Domain context, e.g., a business domain and its core concepts, or generic
  </input>
  <input name="seed_terms" required="false">Optional known terms to seed extractor</input>
  <input name="output_path" required="true" default="docs/sdd/glossary.md">Output path</input>
  <input name="exclude_globs" required="false" default="target/**,build/**,**/generated/**,**/test/**">Excludes</input>
</inputs_to_consult>

## Workflow

<workflow>
  <step number="1" name="enumerate_sources">
    Enumerate term sources per `references/term-sources.md` in priority order:
    class names → public method names → JavaDoc prose → enum values →
    string constants → config property names → DB column names.
  </step>

  <step number="2" name="extract_candidates">
    Extract candidate terms (CamelCase split, snake_case to title case).
    Apply exclusion rules (framework noise).
    Score by frequency, public API presence, hint vocabulary boost.
  </step>

  <step number="3" name="classify">
    Classify each candidate:
    - **Domain term** — business concept (canonize)
    - **Technical term** — framework/library (skip unless project-specific)
    - **Acronym/abbreviation** — expand and link to canonical
    - **Ambiguous** — multiple meanings; route to disambiguation
  </step>

  <step number="4" name="disambiguate">
    For ambiguous terms, apply `references/disambiguation-rules.md`:
    polysemy → split, synonymy → canonical + aliases,
    abbreviation collisions → context-qualify,
    scope conflicts → bounded-context qualifier.
  </step>

  <step number="5" name="enrich">
    For each canonized term:
    - Definition (1-3 sentences, domain context first)
    - Aliases / synonyms / abbreviations
    - 3 source references (path:line)
    - Related terms (cross-refs)
    - Domain category (Entity, Process, Status, Audit, Identity, Generic)
  </step>

  <step number="6" name="format_validate_write">
    Format using `references/output-template.md`. Run inline self-validation.
    On success write to {output_path} and emit:
    `Glossary written to {output_path} with N terms across M categories. Self-validation: PASSED ({timestamp}).`
  </step>
</workflow>

## References

- `references/term-sources.md` — Where to extract; filtering rules
- `references/disambiguation-rules.md` — Polysemy, synonymy, abbreviations, scope
- `references/output-template.md` — Exact glossary structure

## Self-validation (mandatory before write)

- [ ] Every term has: name, category, confidence, definition, ≥1 source reference
- [ ] No definition exceeds 3 sentences
- [ ] No two canonical entries have same name (case-insensitive)
- [ ] Aliases listed under canonical entries, NOT separate
- [ ] Cross-references resolve
- [ ] Source references point to existing locations in current commit
- [ ] No framework-noise terms canonized (web/ORM/serialization framework classes)
- [ ] Domain categories from canonical list (Entity, Process, Status, Audit, Identity, Generic)
- [ ] Acronyms expanded on first use
- [ ] Ambiguous terms resolved or explicitly flagged
- [ ] If a domain_hint is set: the hint's declared core terms ALL present
- [ ] Confidence ratings reflect cohort size (high ≥20; medium 5-19; low 3-4)

If any check fails: fix and re-run. Do NOT write partial glossary.

## Critical rules

<rules>
  <rule severity="block">
    NEVER include framework-noise terms as standalone entries. They appear only as context.
  </rule>
  <rule severity="block">
    NEVER write definitions exceeding 3 sentences. If concept needs more, link to deeper doc.
  </rule>
  <rule severity="block">
    NEVER conflate synonyms into separate entries. Pick one canonical, list aliases.
  </rule>
  <rule severity="block">
    NEVER canonize terms below frequency threshold (3 distinct file refs, OR 1 file + 1 JavaDoc + 1 config).
  </rule>
  <rule severity="warn">
    If a domain_hint is set and < 10 domain-specific terms extracted, calibration may be off. Stop and report.
  </rule>
  <rule severity="warn">
    When a domain_hint declares core terms: verify they are all present and disambiguated.
  </rule>
</rules>

[REVIEW-1: Domain category list (Entity, Process, Status, Audit, Identity, Generic) is a starter set — expand or rename per project if the codebase covers more domains (e.g., Provisioning, Telemetry, Compliance).]

[REVIEW-2: Framework noise exclusion list may need expansion for project-specific frameworks. Add findings during first run.]

[REVIEW-3: If a domain_hint consistently surfaces fewer than its declared core terms, lower frequency threshold for hint-matched terms.]

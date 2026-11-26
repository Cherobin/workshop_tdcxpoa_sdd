---
name: analyze-codebase-patterns
description: Extracts recurring code patterns from a brownfield codebase and produces a structured pattern catalog for SDD artifacts. Calibrated for high-compliance projects (98% threshold for security/audit/data-integrity, 6-category taxonomy with a project-domain-specific category).
---

# Skill: analyze-codebase-patterns

## When to use this skill

<use_when>
- Bootstrapping SDD on an existing brownfield codebase with 50+ classes
- A new contributor (human or AI) needs a pattern catalog to follow
- Undocumented conventions are causing AI drift in code generation
- Preparing input for downstream SDD artifacts (constitution, plan, architecture)
</use_when>

<do_not_use_when>
- The codebase is greenfield (no patterns to extract yet) → use `bootstrap-constitution`
- You only need a glossary of domain terms → use `extract-domain-terms`
- You need to detect protected/sensitive code areas → use `detect-protected-areas`
- The codebase is < 20 files → patterns are not statistically meaningful
</do_not_use_when>

## Inputs

<inputs_to_consult>
  <input name="codebase_root" required="true">
    Absolute path to the codebase root (containing the primary source tree)
  </input>
  <input name="entry_modules" required="false" default="all">
    List of module/package names representing the core domain
  </input>
  <input name="domain_scope" required="false" default="auto-detect">
    Package(s) where the project's core-domain code lives. If "auto-detect", look for paths matching the project's primary domain package(s) (e.g., `{domain}*`)
  </input>
  <input name="output_path" required="true" default="docs/sdd/pattern-catalog.md">
    Where to write the output
  </input>
  <input name="exclude_globs" required="false" default="target/**,build/**,**/generated/**,**/test/**">
    Glob patterns to exclude from analysis
  </input>
</inputs_to_consult>

## Workflow

<workflow>
  <step number="1" name="enumerate">
    Walk the codebase. Enumerate all source files matching includes minus excludes. Group by package. Output a tally: files per package, files per module.
  </step>

  <step number="2" name="categorize">
    For each file, classify into ONE primary category from `references/pattern-categories.md`:
    1. Architectural
    2. Persistence
    3. API contracts
    4. Cross-cutting
    5. Security/audit/data-integrity (CRITICAL — 98% threshold)
    6. {domain}-specific (apply only inside domain_scope)
    Files matching no category go to "uncategorized" (capped at 10% of total).
  </step>

  <step number="3" name="extract_patterns">
    For each category, extract recurring patterns at the thresholds defined in `references/frequency-thresholds.md`. NEVER lower the threshold for security/audit/data-integrity below 98%.
  </step>

  <step number="4" name="format">
    Format using `references/output-template.md`. Each pattern carries: name, frequency (X/Y), canonical example (path:line), 2 contrasting examples, anti-pattern (if found), confidence rating.
  </step>

  <step number="5" name="validate">
    Run the full checklist in `references/self-validation.md`. If any item fails: fix and re-run. Do NOT write a broken catalog.
  </step>

  <step number="6" name="write">
    Write to {output_path}. Output exactly:
    `Pattern catalog written to {output_path} with N patterns across 6 categories. Self-validation: PASSED ({timestamp}).`
    Nothing else.
  </step>
</workflow>

## References (load on demand)

- `references/pattern-categories.md` — The 6 canonical categories with probes per category
- `references/frequency-thresholds.md` — When recurrence becomes a "pattern" (98% rule explained)
- `references/output-template.md` — Required output structure
- `references/anti-patterns.md` — What to flag vs ignore
- `references/self-validation.md` — Pre-write checklist (mandatory)

## Critical rules

<rules>
  <rule severity="block">
    NEVER document a security/audit/data-integrity pattern that appears in fewer than 98% of relevant files. Below 98% it is an inconsistency to flag, NOT a pattern to canonize.
  </rule>
  <rule severity="block">
    NEVER include code blocks longer than 30 lines in the catalog. Use path:line references.
  </rule>
  <rule severity="block">
    NEVER write output until self-validation passes ALL items.
  </rule>
  <rule severity="block">
    NEVER canonize {domain}-specific patterns outside the domain_scope.
  </rule>
  <rule severity="warn">
    If {domain}-specific patterns are found, recommend cross-running `detect-protected-areas` before publishing. Core-domain logic may be export-controlled or contract-restricted.
  </rule>
  <rule severity="warn">
    If > 10% of files are uncategorized, the taxonomy needs revision before re-running. Stop and report.
  </rule>
</rules>

[REVIEW-1: Calibrated for a brownfield codebase on `{primary-language}` / `{framework}` / `{datastore}` (calibrate to the target project's actual stack). Validate categorization accuracy during first run; expect 1-2 iteration passes.]

[REVIEW-2: 98% threshold assumes a high-compliance posture (`{compliance-profile}` — e.g., SOC2, ISO 27001, GDPR; calibrate per project). For lower-stakes projects, threshold may be relaxed to 95% — but this is a deliberate downgrade decision, not a default.]

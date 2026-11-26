---
description: Run extract-domain-terms skill, review output, and write docs/sdd/glossary.md.
auto_execution_mode: 1
---

# Workflow: /bootstrap-glossary

Produce `docs/sdd/glossary.md` by invoking the `extract-domain-terms` skill and reviewing the output. Thin orchestrator — most logic lives in the skill itself.

## When to run

- After `/bootstrap-constitution` (constitution sets terminology context)
- When glossary is stale (codebase evolved significantly)
- When AI agents generating code with inconsistent terminology
- Before `/bootstrap-brownfield` if you want to commit just the glossary first

## When NOT to run

- Codebase has no domain (pure infrastructure)
- Glossary already current and aligned with code
- Constitution does not exist yet → run `/bootstrap-constitution` first

## Workflow

### Step 1: Pre-flight

Verify:
- `skills/extract-domain-terms/SKILL.md` exists
- `docs/sdd/` exists
- `docs/sdd/constitution.md` exists (read for context)
- Codebase root identified
- Recent commit SHA captured for traceability

If `glossary.md` exists:
- **CHECKPOINT**: this run will REPLACE the file
- Show file age, current term count
- WAIT for explicit confirmation
- Default if dismissed: do not proceed

### Step 2: Determine inputs

| Input | Source |
|---|---|
| `codebase_root` | project root |
| `domain_hint` | from constitution (default `{domain}`) |
| `seed_terms` | from constitution non-negotiables that name domain concepts |
| `output_path` | `docs/sdd/glossary.md` |
| `exclude_globs` | project default |

If any missing or ambiguous, ask once with sensible defaults pre-filled.

### Step 3: Invoke skill

Invoke `extract-domain-terms` with determined inputs.

Wait for full skill workflow:
1. Enumerate sources
2. Extract candidates
3. Classify
4. Disambiguate
5. Enrich
6. Format and validate

Verify skill emits "Self-validation: PASSED". If FAILED, do NOT proceed — fix cause first.

### Step 4: Review output

Open generated `glossary.md` and walk these sections WITH user:

**Coverage check (mandatory when the constitution declares core domain terms via `domain_hint`)**:
- Verify the constitution's core domain terms are all present
- For each: confidence rating, alias completeness, definition adequacy
- If any missing or "low" confidence: surface as warning before commit

**Flagged-for-review section**:
- For each flagged term, present conflicting source references
- Choose action (split / pick canonical / merge / human review)
- Apply chosen action and note in catalog metadata

**Below-threshold section**:
- For each candidate, decide: promote (with rationale) or accept exclusion
- Promotions go through `seed_terms` on next regeneration, not via manual edit

**Category distribution sanity check**:
- All 6 categories represented?
- Distribution sensible for the domain (the `{domain}`'s dominant category should dominate)?

### Step 5: Iterate if needed

If review surfaces gaps:
- Adjust `seed_terms` to seed missing terms → re-run skill
- Adjust `domain_hint` if categorization systematically off → re-run
- Add custom signal definitions to project-specific config → re-run

**Do NOT manually edit generated glossary** in ways skill cannot reproduce. Manual additions go in separate `docs/sdd/glossary-manual-additions.md` merged at consumption time.

### Step 6: Write and surface

After review and iteration converge:

```
Glossary written to docs/sdd/glossary.md
Terms canonized: {T}
Aliases: {A}
Below-threshold: {B}
Flagged (resolved during review): {F}
Coverage check (constitution core domain terms): {PASS | WARN: missing X}
Next: run /bootstrap-brownfield (full bootstrap) OR proceed with feature specs
```

WAIT for acceptance before proceeding to other bootstrap workflows.

## Rules

<rules>
  <rule severity="block">
    NEVER skip coverage check when the constitution declares core domain terms via `domain_hint`. Missing core terms means skill mis-calibrated; do not commit half-glossary.
  </rule>
  <rule severity="block">
    NEVER manually edit generated glossary in ways conflicting with skill output. Use seed_terms or custom signals.
  </rule>
  <rule severity="block">
    NEVER write if skill self-validation reports FAILED. Fix cause and re-run.
  </rule>
  <rule severity="warn">
    If review surfaces > 20 flagged terms, codebase has high terminology debt. Recommend terminology workshop before committing.
  </rule>
  <rule severity="warn">
    If category distribution shows > 70% in "Generic", extractor likely failed to recognize domain — recheck `domain_hint` and signal config.
  </rule>
</rules>

[REVIEW-3: Review section walkthrough is dialog-heavy. For higher autonomy modes, pre-resolve flagged items via heuristic and surface only ambiguous cases. Keep safe default at mode 1.]

[REVIEW-4: The constitution's set of core domain terms may need expansion if the codebase covers additional first-class concepts. Calibrate the core-term list per project.]

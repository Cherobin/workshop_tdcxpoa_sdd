# Disambiguation Rules

Apply in order presented; later rules resolve conflicts left by earlier ones.

## Rule 1: Polysemy — same term, different meanings

When term used with materially different meanings, do NOT collapse. Split.

**Example "Record"**:
- Contractual artifact (legal document/agreement)
- Runtime data record (DB row)
- Identifier string (alphanumeric key)

Three distinct concepts. Glossary should have either:
- Three entries with scope qualifiers: "Record (legal)", "Record (runtime)", "Record (key)"
- Or one entry with explicit sub-definitions

**Decision criteria**:
- Different teams/layers? → SPLIT
- Interchangeable in doc-comment prose? → SINGLE entry with sub-definitions
- Precision critical for compliance? → SPLIT

## Rule 2: Synonymy — different terms, same meaning

Multiple terms for same concept → pick ONE canonical, list others as aliases.

**Example**: "Identifier", "Reference", "Code" → all refer to the same identifier concept.
- Canonical: "Identifier"
- Aliases: "Reference", "Code"

**Selection criteria for canonical (priority order)**:
1. Most frequent in code (highest reference count)
2. Most precise (less generic)
3. Most consistent with the project's or industry standard
4. Tie-breaker: shortest

Aliases must NOT have own entries — redirect via "See [Identifier]".

## Rule 3: Abbreviations and acronyms

Always expand on first use in definition body. Entry uses canonical (most-used) form; other form is alias.

**Example**:
- Entry: "ID"
- Aliases: "Identifier"
- Definition: "Identifier (ID) — a unique key for ..."

**Rule**:
- Universally recognized abbreviation → abbreviation canonical (ID, API, DTO)
- Project-specific or non-obvious → expansion canonical
- Always note expansion in definition body

## Rule 4: Abbreviation collision

Same abbreviation, different meanings:

**Example**: "PO" = "Purchase Order" or "Product Owner"
- Both must be glossed
- Both reference each other: "Note: Not to be confused with PO (Product Owner) — see [Product Owner]"

## Rule 5: Generic English vs domain meaning

Domain term overlapping with general English → glossary surfaces DOMAIN-SPECIFIC meaning.

**Example**: "Draft"
- English: a preliminary or rough version
- In `{domain}`: a saved-but-not-yet-finalized record state

Glossary defines second. Add "Notes" if general English meaning could cause confusion.

## Rule 6: Scope qualification (bounded contexts)

Term with different meanings in different contexts → qualify with context.

**Example**:
- "Account" in Identity = user account (auth)
- "Account" in Finance = financial account (balance, charges)
- Entries: "Account (Identity)" and "Account (Finance)"

Scope qualification: parentheses, capitalized context name, after term.

## Rule 7: Verb vs noun forms

Same root with both verb and noun in active use:

**Example**: "Approve" (verb) and "Approval" (noun/process)
- If both used → both get entries
- Cross-reference: "See also: Approval"

When only one form used → only that form gets entry. Do NOT invent the other.

## Rule 8: Composite terms

Composite term = multi-word term whose meaning is more specific than sum of parts.

**Example**: "Retention Window" — defined period during which data is kept before deletion. More specific than "retention" + "window". Deserves entry.

**Rule**:
- Composite has precise domain definition differing from sum-of-parts → ENTRY
- Just adjective + noun with sum-of-parts meaning → no separate entry

## Rule 9: Plural and inflected forms

Canonical entry uses SINGULAR form. Plurals/possessives/inflections NOT separate entries.

**Exception**: plural has distinct meaning:
- "Records" as a product line or module (the whole platform)
- "Record" as a single record
- → SPLIT with scope: "Record" and "Records (product line)"

## Rule 10: Domain hint conflict resolution

When `domain_hint` suggests one meaning but code suggests another:
- Code usage wins for canonical entry choice
- Hint-suggested meaning gets note in definition body
- Severe conflict → flag for human review

## Conflict resolution priority

When rules above conflict:

1. **Domain precision wins** — split if precision at stake
2. **Compliance/audit clarity wins** — split if collapsing risks audit ambiguity
3. **Reader experience second** — avoid 50 entries when 30 capture same with cross-refs
4. **Code consistency last** — don't let inconsistent code force inconsistent glossary

## Disambiguation worksheet (per ambiguous term)

```
Term: ___________
Total occurrences: ___ (across N files)
Distinct meanings observed:
  1. ___________________________  (in files: ...)
  2. ___________________________  (in files: ...)

Are meanings separated by package/module? YES / NO / PARTIAL
Are meanings interchangeable in doc comments? YES / NO
Is precision critical for compliance? YES / NO

Decision:
  [ ] Single entry with sub-definitions
  [ ] Split into N entries with scope qualifiers
  [ ] Pick canonical and list aliases
  [ ] Flag as unresolvable — escalate

Rationale: ____________________________________________
```

[REVIEW-6: Validate polysemous-term disambiguation (e.g., a term like "Record") against the project's internal taxonomy. A project may distinguish variants such as "Record" vs "Record Agreement" vs "Record Instance" vs "Record File".]

[REVIEW-7: When term cannot be confidently disambiguated from code alone, flag for human review rather than guess. Wrong disambiguation propagates to AI-generated code and is hard to undo.]

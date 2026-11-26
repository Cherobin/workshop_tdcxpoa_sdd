---
description: Discover the projects in a workspace (auto-scan for build manifests), register them in dependencies.yaml, and bootstrap SDD artifacts in each — in one execution. Generic and domain-agnostic.
---

# Workflow: /bootstrap-multi-project

Discovers every project/module in the current workspace, registers them into
`dependencies.yaml`, then runs `/bootstrap-brownfield` across each one, creating a
`docs/sdd/` structure per project.

The project list is **not** hardcoded. It is discovered at run time (Step 1) so this
workflow works in any workspace, with any stack, in any domain.

## Purpose

Implements the meta-project architecture where:
- Framework (skills, workflows, rules) lives in `sdd-eld/` (central, generic)
- Each project gets its own `docs/sdd/` outputs (local, project-specific)
- Shared terms consolidated in `sdd-eld/shared/glossary.md`
- The discovered project registry is written to `sdd-eld/dependencies.yaml`
  (schema reference: `dependencies.example.yaml`)

**Result**: 1 workflow execution → all discovered projects bootstrapped.

## When to run

- Initial SDD adoption across a workspace
- After adding/removing projects (re-discovery updates the registry)
- After a major framework update requiring re-bootstrap
- Before a compliance audit (snapshot all projects)

## When NOT to run

- A single project needs an update → use `/bootstrap-brownfield` on that project
- Constitution doesn't exist for a project → `/bootstrap-constitution` handles it per project
- Projects have diverged significantly → bootstrap individually for finer control

## Prerequisites

### Framework Structure
```
sdd-eld/
├── AGENTS.md                    ✓ project context
├── shared/glossary.md           ✓ shared canonical terms
├── dependencies.example.yaml    ✓ registry schema reference
├── dependencies.yaml            ← generated/updated by Step 1 (may not exist yet)
├── .windsurf/
│   ├── rules/                   ✓ always-on principles
│   └── workflows/               ✓ slash commands
└── skills/                      ✓ 3 bootstrap/analysis skills
```

### Environment
- [ ] A `workspace_root` to scan (default: the parent directory of `sdd-eld/`, or a path you provide)
- [ ] Each source project has a recognizable source dir (`src/` or equivalent)
- [ ] Git repos are clean (no uncommitted changes that would be lost)
- [ ] Sufficient disk space for one `docs/sdd/` output per project

## Workflow Steps

### Step 1: Discover & register projects  ← makes this generic

**Goal**: build the project registry by scanning the workspace, not from a hardcoded list.

1. Determine `workspace_root`:
   - Use the path the user provides, else default to the parent of `sdd-eld/`.
   - Confirm the root with the user before scanning.

2. **Auto-scan for build manifests.** Walk `workspace_root` (skip `node_modules`, `.git`,
   `build`, `target`, `dist`, `vendor`) and treat a directory as a project when it contains
   any recognized manifest:

   | Manifest | Ecosystem | Inferred tech_stack hint |
   |----------|-----------|--------------------------|
   | `pom.xml` | Maven (JVM) | JVM / Maven |
   | `build.gradle` / `build.gradle.kts` | Gradle (JVM) | JVM / Gradle |
   | `package.json` | Node.js | JavaScript/TypeScript |
   | `go.mod` | Go | Go |
   | `pyproject.toml` / `setup.py` / `requirements.txt` | Python | Python |
   | `Cargo.toml` | Rust | Rust |
   | `*.csproj` / `*.sln` | .NET | C# / .NET |
   | `composer.json` | PHP | PHP |
   | `Gemfile` | Ruby | Ruby |

   Extend this table as needed — the point is signal-based detection, not a fixed list.

3. For each discovered project, derive:
   - `name` (directory name; normalize if needed)
   - `path` (relative to `workspace_root`)
   - `tech_stack` (from the manifest + lockfiles)
   - `has_source` (true unless it's a pure config/catalog project with no source dir)

4. Infer `depends_on` / `consumed_by` where cheaply detectable (e.g. internal library
   coordinates in manifests). Leave blank when unknown — do not guess.

5. **Write/update `sdd-eld/dependencies.yaml`** using the schema in
   `dependencies.example.yaml` (`projects:` entries).

6. **CHECKPOINT — confirm the registry** before bootstrapping anything:
```
Discovered {N} projects in {workspace_root}:

  [1] {name}  ({tech_stack})  path: {path}  source: {yes/no}
  [2] ...

Written to: sdd-eld/dependencies.yaml

Decision needed: Proceed to bootstrap all {N}? Edit/remove any first?
Default if dismissed: Do not proceed.
```

If discovery finds nothing, STOP and surface guidance (wrong `workspace_root`, or an
unrecognized ecosystem to add to the manifest table).

> If `dependencies.yaml` already exists, Step 1 reconciles: add newly-found projects, flag
> registered projects whose path no longer resolves, and never silently drop manual edits —
> surface a diff and ask.

### Step 2: Create docs/sdd/ structure in each project

For each source project:
```
{project-path}/
└── docs/
    └── sdd/
        ├── constitution.md       ← to be generated
        ├── glossary.md           ← to be generated
        ├── pattern-catalog.md    ← to be generated
        ├── protected-areas.md    ← to be generated
        ├── bootstrap-report.md   ← to be generated
        └── specs/                ← empty dir for future specs
```

**Create directories if missing.** If `docs/sdd/` already exists with artifacts:

**CHECKPOINT per project**:
```
Project: {project-name}
Existing artifacts found in docs/sdd/ (generated: {dates})

Action: REPLACE all artifacts with a fresh bootstrap?
  [Y] Yes, replace all (recommended for refresh)
  [N] No, skip this project
  [S] Selective — choose which artifacts to replace

Default if dismissed: Skip this project
```

### Step 3: Bootstrap each project sequentially

Process in dependency order (dependencies before their consumers, per the registry).

#### 3.1 Set project context
```
Current project: {project-name}
Path: {project-path}
Tech stack: {tech_stack}
Depends on: {list}    Consumed by: {list}
```

#### 3.2 Execute /bootstrap-brownfield
Inputs:
- `codebase_root`: `{project-path}/src/` (or equivalent)
- `output_path`: `{project-path}/docs/sdd/`
- `domain_hint`: `{domain}` (elicited once, or per project if they differ)
- `compliance_profile`: `{compliance-profile}`
- `commit_sha`: current git commit

Execution:
1. `analyze-codebase-patterns` → `pattern-catalog.md`
2. `extract-domain-terms` → `glossary.md`
3. `detect-protected-areas` → `protected-areas.md`
4. Cross-validate artifacts
5. Generate `bootstrap-report.md`

For **non-source projects** (`has_source: false`, e.g. a version catalog or config repo):
skip steps 1–3; generate a minimal `constitution.md` + a documentation reference only.

**Validation**: each skill must pass self-validation before proceeding. On failure, log it,
mark the project FAILED/PARTIAL, and continue with the remaining projects (don't block others).

#### 3.3 Generate project-specific constitution
Create `{project-path}/docs/sdd/constitution.md` from the registry entry + `sdd-eld/AGENTS.md`:
```markdown
# Project Constitution: {project-name}

**Project**: {project-name}
**Domain**: {domain}
**Compliance Profile**: {compliance-profile}
**Generated**: {timestamp}
**Commit**: {git-sha}
**Framework Version**: 2.0.0

## 1. Project Purpose and Scope
{from registry description}

## 2. Technology Stack
{from registry tech_stack}

## 3. Dependencies
**Depends on**: {list}   **Consumed by**: {list}   **Contracts exposed**: {list}

## 4. Compliance and Regulatory Obligations
Inherits `{compliance-profile}` from the framework. Project-specific additions: {…}

## 5-12. [Standard sections inherited from sdd-eld/AGENTS.md]

## Local Overrides
{Empty — see docs/sdd/overrides/ for any exceptions}
```

#### 3.4 Track progress
```
Multi-project bootstrap progress:
[✓] {project-a} (95s)
[✓] {project-b} (120s)
[⚠] {project-c} (PARTIAL — skill timeout)
[▶] {project-d} (in progress...)
[ ] {project-e}
```

### Step 4: Consolidate shared terms

After all projects are bootstrapped, identify shared terms:
- Appears in **3+** project glossaries
- Consistent definition across projects
- Core domain concept (not technical jargon)

Process: extract terms from every project glossary → group case-insensitively → count →
filter `>= 3` → validate consistency → promote to `sdd-eld/shared/glossary.md`:
```markdown
## {Term}
**Canonical Source**: {project}
**Projects Using**: {list} ({count}/{N})
**Confidence**: high
**Definition**: {consolidated}
**Related Terms**: {cross-references}
```
Then add a back-reference in each project glossary pointing to the shared entry.

### Step 5: Cross-project validation

- **Shared term consistency** — no conflicting definitions; aliases mapped
- **Contract validation** — declared dependencies have matching contracts (registry `contracts`)
- **Pattern alignment** — security/audit/data-integrity patterns at comparable adoption
- **Protected area coverage** — critical categories flagged in all source projects

### Step 6: Generate multi-project summary

Write `sdd-eld/multi-project-bootstrap-summary.md`:
```markdown
# Multi-Project Bootstrap Summary

**Generated**: {timestamp}
**Framework Version**: 2.0.0
**Projects Bootstrapped**: {done}/{N}
**Total Execution Time**: {seconds}s

## Project Status
| Project | Status | Patterns | Terms | Protected Areas | Warnings |
|---|---|---|---|---|---|
| {name} | ✓ PASS | … | … | … | … |
| {name} | ⚠ PARTIAL | … | … | … | … |
| {name} | ⊘ SKIPPED (no source) | — | — | — | — |

## Shared Terms Promoted
{N} terms promoted to shared/glossary.md: {list with x/{N} counts}

## Cross-Project Validation
Contract consistency: {…}   Pattern alignment: {…}   Protected area coverage: {…}

## Critical Warnings
{aggregate}

## Recommended Next Steps
1. Review individual bootstrap reports
2. Address any security/pattern gaps
3. Resolve cross-validation inconsistencies
4. Run `/bootstrap-select-examples` per project
5. Begin feature specs using consolidated artifacts

## Acceptance Criteria
- [ ] All source projects passed individual bootstrap
- [ ] Shared terms consolidated and validated
- [ ] Cross-project validation passed
- [ ] Critical warnings addressed
- [ ] Tech lead + compliance review completed

Status: DRAFT until all criteria met.
```

### Step 7: Surface final checkpoint
```
═══════════════════════════════════════════════════════
MULTI-PROJECT BOOTSTRAP COMPLETE
═══════════════════════════════════════════════════════

Workspace: {workspace_root}
Projects: {done}/{N}  ({skipped} skipped: no source)

Artifacts created: ~5 per source project
Shared terms promoted: {N}
Total execution time: {m}m {s}s

Critical warnings: {count}   Cross-validation issues: {count}

Status: DRAFT until acceptance criteria met
Review: sdd-eld/multi-project-bootstrap-summary.md
═══════════════════════════════════════════════════════
```

WAIT for acceptance before marking complete.

## Error Handling

- **Project-level failure**: log, mark FAILED with reason, continue; never block the batch.
- **Skill-level failure**: log which skill, skip dependent skills, mark PARTIAL, continue.
- **Path resolution failure** (registered path gone): surface, offer to update `dependencies.yaml`.
- **Discovery finds nothing**: STOP; check `workspace_root` and the manifest table.

## Performance Considerations

- Projects bootstrapped **sequentially** for stability (dependencies first)
- Non-source projects skip extraction skills
- Shared-term consolidation runs once, at the end
- Rough estimate: 2–15 min per project depending on size

## Rules

<rules>
  <rule severity="block">
    NEVER hardcode a project list. Step 1 discovery is the source of the registry.
  </rule>
  <rule severity="block">
    NEVER skip a project without explicit user confirmation.
  </rule>
  <rule severity="block">
    NEVER overwrite manual edits in dependencies.yaml silently — reconcile and surface a diff.
  </rule>
  <rule severity="block">
    NEVER mark the multi-project bootstrap ACCEPTED automatically — requires human review.
  </rule>
  <rule severity="warn">
    If > 2 projects fail, recommend stopping and investigating the root cause.
  </rule>
  <rule severity="warn">
    If shared-term consolidation finds < 3 shared terms, flag possible domain misalignment.
  </rule>
</rules>

## Related Workflows

- `/bootstrap-brownfield` — single project bootstrap (invoked per project here)
- `/bootstrap-constitution` — generate a constitution only
- `/bootstrap-select-examples` — pick canonical examples (run per project afterward)

## References

- Registry schema: `sdd-eld/dependencies.example.yaml`
- Generated registry: `sdd-eld/dependencies.yaml`
- Shared terms: `sdd-eld/shared/glossary.md`
- Framework context: `sdd-eld/AGENTS.md`

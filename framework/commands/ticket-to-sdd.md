---
description: Bootstrap SDD from ticket JSON - extract code, initialize SDD artifacts, and create spec
---

# Ticket to SDD Workflow

This workflow automates the complete process of bootstrapping SDD from a ticket JSON file.

## Prerequisites

- Ticket JSON file in `c:\temp\ticket_json_files\`
- `commit_extractor.sh` script available
- `sdd-eld` directory with SDD templates

## Steps

### 1. Identify the ticket JSON file

Locate the ticket JSON file you want to process. The file should contain:
- `metadata.commit_hash` - the commit to extract
- `metadata.repo_name` - one of the project's configured repository names
- `description` - ticket description for spec generation

### 2. Extract commit_hash and repo_name from ticket

Read the ticket JSON and extract:
```
commit_hash = ticket.metadata.commit_hash
repo_name = ticket.metadata.repo_name
```

Validate that `repo_name` is one of the project's configured repository names.

### 3. Execute commit_extractor.sh

// turbo
Run the commit extractor script:
```bash
bash c:\temp\commit_extractor.sh <repo_name> <commit_hash>
```

This creates:
- `/tmp/eval_<repo>_<hash>_<timestamp>/workspace_parent_commit/` - the workspace at parent commit
- `/tmp/eval_<repo>_<hash>_<timestamp>/diff_files/` - diff files for reference

Capture the `WORKSPACE_DIR` path from the script output.

### 4. Copy sdd-eld to workspace

// turbo
Copy the SDD template structure to the workspace:
```bash
cp -r c:\temp\sdd-eld/.windsurf <WORKSPACE_DIR>/.windsurf
cp c:\temp\sdd-eld/AGENTS.md <WORKSPACE_DIR>/AGENTS.md
cp c:\temp\sdd-eld/dependencies.yaml <WORKSPACE_DIR>/dependencies.yaml
mkdir -p <WORKSPACE_DIR>/docs/sdd
```

### 5. Create docs/sdd directory structure

// turbo
Initialize the SDD directory structure:
```bash
mkdir -p <WORKSPACE_DIR>/docs/sdd/specs
mkdir -p <WORKSPACE_DIR>/docs/sdd/examples
```

### 6. Execute SDD bootstrap sequence

Run the full bootstrap workflow automatically:

**6.1. Bootstrap Constitution**
```
/bootstrap-constitution
```
Wait for completion. This produces `docs/sdd/constitution.md`.

**6.2. Bootstrap Coding Conventions**
```
/bootstrap-coding-conventions
```
Wait for completion. This produces `docs/sdd/coding-conventions.md`.

**6.3. Bootstrap Brownfield (Pattern Catalog + Glossary + Protected Areas)**
```
/bootstrap-brownfield
```
Wait for completion. This produces:
- `docs/sdd/pattern-catalog.md`
- `docs/sdd/glossary.md`
- `docs/sdd/protected-areas.md`
- `docs/sdd/bootstrap-report.md`

**6.4. Select Canonical Examples**
```
/bootstrap-select-examples
```
Wait for completion. This produces `docs/sdd/examples/` with annotated code extracts.

### 6.5. Validate Ticket Quality (Recommended)

```
/validate-ticket-quality
```

This step validates ticket metadata before spec creation:
- Checks for ambiguous terms ("schema", "create", "fix")
- Verifies technical completeness (target files, approach)
- Validates acceptance criteria quality
- Confirms alignment with codebase patterns

**Scoring**:
- 80-100: PASS — proceed to spec creation
- 60-79: NEEDS_CLARIFICATION — review warnings, proceed with caution
- 0-59: FAIL — return ticket for clarification before proceeding

This produces `docs/sdd/specs/<ticket.id>/validation-report.md`.

**If score < 60**: Stop and return clarification requests to ticket author. Do NOT proceed with vague or incomplete tickets.

### 7. Create spec from ticket description

Extract the ticket information:
- `ticket.id` - feature ID
- `ticket.title` - feature title
- `ticket.description` - detailed description
- `ticket.acceptance_criteria` - acceptance criteria
- `ticket.metadata.story_link` - ticket tracker link
- `ticket.metadata.merge_request` - MR link

Create the spec directory:
```bash
mkdir -p <WORKSPACE_DIR>/docs/sdd/specs/<ticket.id>
```

Run the spec creation workflow:
```
/roadmap-create-spec
```

Provide the workflow with:
- Feature ID: `<ticket.id>`
- Ticket description: `<ticket.description>`
- Acceptance criteria: `<ticket.acceptance_criteria>`
- Story link: `<ticket.metadata.story_link>`
- MR link: `<ticket.metadata.merge_request>`

This produces `docs/sdd/specs/<ticket.id>/spec.md`.

### 7.5. Validate Delta Markers (Brownfield-First)

```
/spec-delta-markers
```

This validates the spec uses brownfield-first delta markers:
- Classifies each change as ADDED / MODIFIED / REMOVED
- Validates ADDED against constitution and pattern catalog
- Validates MODIFIED against protected-areas policies (RESTRICTED/FORBIDDEN)
- Validates REMOVED has deprecation path
- Checks delta ratio >= 50% (spec describes changes, not entire system)

**If delta ratio < 50%**: STOP — spec is overscoped. Reduce scope to focus only on deltas before proceeding.

**If MODIFIED touches FORBIDDEN protected area**: STOP — requires compliance sign-off.

This produces delta analysis in the spec or as separate validation output.

### 8. Validate spec size

```
/validate-spec-size
```

Ensure the spec meets sizing constraints before proceeding to planning.

### 9. Summary

Report completion status:
- Workspace location: `<WORKSPACE_DIR>`
- SDD artifacts created:
  - Constitution
  - Glossary
  - Coding Conventions
  - Pattern Catalog
  - Protected Areas
  - Examples
  - Spec for ticket `<ticket.id>`

The workspace is now ready for:
- `/roadmap-plan` - to create implementation plan
- `/roadmap-tasks` - to break down into tasks
- `/roadmap-implement` - to execute implementation

## Notes

- This workflow assumes SSH access to the project's remote Git repositories
- The commit_extractor.sh script requires git credentials
- All SDD bootstrap steps must complete before spec creation
- Spec creation cross-references the pattern catalog and glossary
- The workspace is at the parent commit, ready for implementing the changes

## Error Handling

If any step fails:
1. Check that `repo_name` is one of the project's configured repository names
2. Verify commit_hash exists in the repository
3. Ensure SSH keys are configured for remote Git access
4. Check that sdd-eld directory structure is complete
5. Review bootstrap-report.md for any pattern extraction issues

## Compliance Notes

This workflow respects:
- **Checkpoint 5**: Pauses between SDD phases (bootstrap → validation → spec → plan → tasks → implement)
- **Checkpoint 6**: Pauses when ticket validation fails (score < 60)
- **Principle 1**: Spec before code - spec is created from ticket before any implementation
- **Principle 5**: Pattern catalog is established before spec creation
- **Principle 4**: Glossary is available for spec vocabulary
- **Ticket Quality Gate**: Validates ticket information before spec creation to prevent spec drift

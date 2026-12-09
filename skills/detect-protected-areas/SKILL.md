---
name: detect-protected-areas
description: Identifies and catalogs protected areas in a brownfield codebase — code paths requiring elevated care due to compliance, security, business-criticality, data-integrity, or regulatory constraints. Calibrated per project via a compliance profile (e.g., SOC2, ISO 27001, GDPR — calibrate per project). Outputs protected-areas.md with per-area action policies.
---

# Skill: detect-protected-areas

## Why this skill exists

AI agents on enterprise codebases routinely make changes that look correct but violate non-functional constraints invisible from the code itself: weakening authentication, breaking audit-log append-only guarantees, refactoring business-critical validation logic, modifying export-controlled logic, touching pricing calculations. These mistakes are expensive to find (often only at audit time) and expensive to fix.

This skill produces a machine-readable catalog of protected areas and the action policies that apply. Downstream skills, workflows, and AI agents consult this catalog BEFORE proposing changes in any flagged area.

## When to use

<use_when>
- Bootstrapping SDD on existing codebase with compliance/security/regulatory exposure
- Codebase contains business-critical, audit, payments, crypto, PII, or regulated logic
- AI agents will operate on codebase autonomously or semi-autonomously
- Preparing for external audit (SOC2, ISO 27001) and need code-level inventory
- Previous incident traced back to AI/contributor changes in sensitive code
</use_when>

<do_not_use_when>
- Greenfield codebase with no sensitive logic yet → seed protections via constitution
- Purely internal tooling with no compliance/security exposure
- Current accurate `protected-areas.md` exists and codebase has not changed → skip
- You only need code patterns → use `analyze-codebase-patterns`
- You only need glossary → use `extract-domain-terms`
</do_not_use_when>

## Recall over precision

This skill favors **recall** (catch every protected area) over **precision** (avoid false positives).

Cost of missing a protected area (AI weakens crypto, breaks audit immutability, alters access/eligibility enforcement) is materially higher than false flag (contributor briefly checks if their refactor needs review). False positives surfaced with "low confidence" tag, reviewable manually.

For precision-tuned version (e.g., automated CI gates), use `mode = strict`.

## Inputs

<inputs_to_consult>
  <input name="codebase_root" required="true">Absolute path to codebase root</input>
  <input name="compliance_profile" required="false" default="generic">
    Profile: generic, or a named profile (e.g., soc2, iso27001, gdpr)
  </input>
  <input name="custom_signal_file" required="false">Path to optional YAML extending default signals</input>
  <input name="mode" required="false" default="recall">recall (flag liberally) or strict (precision-tuned)</input>
  <input name="output_path" required="true" default="docs/sdd/protected-areas.md">Output path</input>
  <input name="exclude_globs" required="false" default="target/**,build/**,**/generated/**">
    Excludes. NOTE: test/** NOT excluded by default — security tests are also protected.
  </input>
</inputs_to_consult>

## Workflow

<workflow>
  <step number="1" name="enumerate">
    Walk codebase, enumerate files matching includes minus excludes. Group by package and module.
  </step>

  <step number="2" name="signal_scan">
    Scan each file for protection signals per `references/protection-signals.md`:
    - Path-based (security/, audit/, crypto/, regulated/, payment/)
    - Annotation (@Protected, @AuditRequired, @SecurityCritical)
    - Import (crypto/security libraries, auth frameworks)
    - Behavior (HMAC, signature, encryption, audit writes)
    - Comment markers (// PROTECTED, // SECURITY-CRITICAL)
    - Documentation (@see compliance docs, audit references)
  </step>

  <step number="3" name="classify">
    For each file with at least one signal, classify into one or more of 6 categories:
    1. Compliance & Audit
    2. Security & Cryptography
    3. Business-Critical Logic
    4. Data Integrity
    5. Export Control & Regulatory
    6. External Contract

    Multi-category classification is expected (file can be both Security AND Compliance).
  </step>

  <step number="4" name="score_confidence">
    Assign confidence per area:
    - Multiple strong signals → high
    - Single strong signal OR multiple weak → medium
    - Single weak signal → low

    Low-confidence still flagged. Reviewable but not silently dropped.
  </step>

  <step number="5" name="apply_policies">
    For each protected area, attach action policy from `references/action-policies.md`:
    - ALLOWED actions (read, test, document)
    - ALLOWED-WITH-REVIEW actions (additive changes that need awareness, not full approval)
    - RESTRICTED actions (refactor, rename, extract — require explicit approval)
    - FORBIDDEN actions (delete, weaken, replace primitives, alter audit/signing)

    Multi-category areas inherit MOST RESTRICTIVE policy.
  </step>

  <step number="6" name="format_validate_write">
    Format using `references/output-template.md`. Run inline self-validation.
    On success write and emit:
    `Protected-areas catalog written to {output_path} with N areas across M categories. Self-validation: PASSED ({timestamp}).`
  </step>
</workflow>

## References

- `references/protection-signals.md` — Detection; signal taxonomy; confidence rubric
- `references/action-policies.md` — Per-category policies (4-tier)
- `references/output-template.md` — Exact catalog structure

## Self-validation (mandatory before write)

Run full checklist from `references/self-validation.md` before writing output.

Key checks:
- Every protected area has required fields (path, categories, confidence, signals, policy)
- Mandatory areas flagged (crypto/, security/, audit/ packages)
- Confidence ratings match signal counts
- Action policies from 4-tier list only

If any check fails: fix and re-run. Cost of incomplete catalog is HIGH.

## Critical rules

<rules>
  <rule severity="block">
    NEVER write the catalog if mandatory areas are missing (secret/credential handling, audit writes, crypto primitives) when the compliance_profile requires them. If signals don't surface them, signal config is broken — fix it, don't write incomplete output.
  </rule>
  <rule severity="block">
    NEVER classify area as protected without listing specific signals matched. "Reason: feels sensitive" not acceptable.
  </rule>
  <rule severity="block">
    NEVER produce action policies allowing modification of audit-log writes, signature verification, or credential/token validation without explicit human approval. FORBIDDEN by default.
  </rule>
  <rule severity="block">
    NEVER include actual sensitive content (keys, secrets, PII) in catalog. Reference by path:line only.
  </rule>
  <rule severity="warn">
    If recall mode flags > 30% of files, codebase is unusually compliance-heavy OR signals too liberal. Surface and recommend manual review.
  </rule>
  <rule severity="warn">
    If strict mode flags < 5% of files in a high-rigor `{compliance-profile}` profile, signals too tight. Warn that strict mode may miss real protected areas.
  </rule>
</rules>

[REVIEW-1: A high-rigor `{compliance-profile}` profile typically assumes an internal audit posture plus frameworks like SOC2 Type II / ISO 27001 / GDPR. Verify against your actual compliance posture; profiles may need region-specific variants.]

[REVIEW-2: Signal taxonomy uses JVM-flavored examples. For other languages/frameworks (`{primary-language}` variants — Kotlin, Python, JS/TS, Go, etc.), add equivalent signal definitions.]

[REVIEW-3: Recall vs strict mode threshold (30%/5%) is heuristic. Adjust after first run reveals natural distribution.]

[REVIEW-4: Action policy enforcement is documentary, not technical. For technical enforcement (CODEOWNERS, branch protection, CI gates), pair with separate enforcement layer.]

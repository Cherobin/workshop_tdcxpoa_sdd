# Shared Glossary — SDD Framework

Canonical vocabulary shared across the projects in a workspace. Terms here appear in
**3+ projects** with a consistent meaning and take **precedence over local project
glossaries** (`docs/sdd/glossary.md`).

- **Source of truth for term definitions**: the `canonical_source` project's glossary
- **Producer**: `/bootstrap-multi-project` (Step 4) consolidates local glossaries here
- **Consumers**: `/roadmap-create-spec` (disambiguation), `/bootstrap-glossary`,
  the `extract-domain-terms` skill (self-validation cross-check)

If a local glossary conflicts with a term defined here, the shared definition wins.
Propose changes to a shared term via a framework change, not a local override.

> The entries below are **illustrative, domain-neutral placeholders**. They are seeded from
> `dependencies.example.yaml` purely to show structure. Real shared terms are consolidated
> from your projects' glossaries on the next `/bootstrap-multi-project` run — replace these.

---

## Order

- **Definition**: A customer request that triggers downstream processing.
- **Aliases**: Purchase Request
- **Canonical source**: `service-core`
- **Projects using**: core, orchestrator, gateway (3/N)
- **Related terms**: Account

## Account

- **Definition**: An individual or organization that owns records in the system.
- **Aliases**: Customer, Tenant
- **Canonical source**: `service-core`
- **Projects using**: core, orchestrator, gateway (3/N)
- **Related terms**: Order

## Audit

- **Definition**: Systematic recording of activities for compliance/traceability.
- **Canonical source**: `service-core`
- **Projects using**: core, orchestrator, common (3/N)
- **Related terms**: Compliance & Audit (a protected-area category)

---

**Promotion rule**: a term is promoted here only when it appears in **3+** project glossaries
with a consistent definition. Re-validate counts on each `/bootstrap-multi-project` run.

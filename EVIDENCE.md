# Evidence base

Why this framework is designed the way it is — grounded in the research literature, and
**honest about what is proven vs merely well-motivated**. Findings below survived a
multi-source deep-research pass with 3-vote adversarial verification (only claims that no
verifier could refute are kept). Numbers are time-bound to their studies and will drift.

## What the evidence validates

| Design choice | Evidence | Strength |
|---|---|---|
| **Glossary / canonical vocabulary** | "Persistent" ambiguities evade whole RE teams and cause no damage only because humans subconsciously disambiguate them **using shared tacit context** — exactly what an AI agent lacks. A canonical glossary supplies that context explicitly. (Berry et al., *Science of Computer Programming*, 2020) | Strong (small qualitative sample) |
| **Spec→code traceability** (specs cite `file:line`, ACs map to deliverables) | More complete requirements traceability is associated with a **lower expected defect rate**, of practical value to any project. (Rempel & Mäder, *IEEE TSE*, 2016) | Moderate (single top-tier observational study) |
| **Checkpoints + human governance on brownfield** | Frontier agents drop from ~70% on public benchmarks to **~18–23% on realistic/proprietary/brownfield tasks** (SWE-Bench Pro, 2025). Brownfield is far harder than benchmarks imply. | Strong (recent preprints, cross-corroborated) |
| **Honest-uncertainty reporting** | Agent failures are dominated by **flawed reasoning and spec/constraint misinterpretation** (~65%), not missing knowledge; they surface as "hallucinative actions" — wrong actions, not just wrong text. (Failure study arXiv 2509.13941; MIRAGE-Bench arXiv 2507.21017, 2025) | Strong |
| **Patterns over invention / repo-grounding** | Grounding generation in repository context via **iterative** retrieval measurably improves output (RepoCoder, EMNLP 2023) — but see the caveat below. | Moderate (code-completion metrics, not full correctness) |
| **Adversarial / peer-review verification** | Adding an explicit peer-review-style oversight step resolved **+22.2%** of issues a single agent had failed. (arXiv 2509.13941, 2025) | Medium (single preprint) |

## What the evidence says to do *differently*

1. **"Tests pass" is an inadequate proxy for correctness.** In SWE-bench, ~**31%** of patches
   that "passed" did so only because the tests were too weak, and ~**33%** had the solution
   leaked in the issue. (SWE-Bench+, arXiv 2410.06992, 2024). → Acceptance criteria must require
   tests that **verify behavior** (plus negative cases), and human/end-to-end verification on
   critical paths — not merely a green test run.

2. **Grounding must be selective, not naive RAG.** A large fraction of retrieved context is
   **unhelpful or actively harmful** to code models. (Repoformer, arXiv 2403.10059, 2024). →
   The pattern-catalog's *curated canonical examples* are the grounding; more context is not
   better.

3. **Guard the dominant failure mode: constraint infidelity.** Failures cluster as actions
   unfaithful to (i) the instructions/spec, (ii) prior decisions/history, or (iii) the observed
   code (MIRAGE-Bench taxonomy). → A change should be explicitly checked for faithfulness to all
   three before it is accepted.

4. **Do not trust benchmark-implied agent competence.** SWE-bench scores are inflated by
   solution leakage and memorization/contamination. (SWE-Bench+, 2024; arXiv 2512.10218, 2025).
   → Validate the agent's output against *this* repo's reality, not assumed capability.

5. **The human gate only works if the human actually reviews.** Automation complacency /
   automation bias is a well-established failure of human oversight. (Parasuraman & Manzey,
   *Human Factors*, 2010). → Checkpoints must resist rubber-stamping.

## Honest caveats (do not overstate)

- **The "specs prevent defects" link is under-validated by the RE field itself.** Requirements
  research "mostly fails to connect requirements quality to its impact on subsequent development"
  (Frattini et al., *Requirements Engineering* journal, 2021/2023). The direction is believed and
  motivated, **not conclusively proven**. Treat spec-before-code as a well-reasoned bet.
- **AI assistance is not a guaranteed speedup.** In an RCT, experienced developers on mature
  repos were **19% slower** with early-2025 AI tools while *believing* they were ~20% faster
  (METR, 2025) — a large perception gap. Measure real outcomes; don't assume benefit.
- **Governance specifics are thin in the literature.** Direct empirical evidence on approval-gate
  effectiveness and trust calibration for AI code changes is limited — an open question, not a
  settled result. Code-review effectiveness research (McIntosh et al., *EMSE* 2016) supports
  review generally, but not our specific checkpoint design.
- Benchmark percentages are tied to specific 2025 model cohorts and **will change**.

## Sources (key)

- Berry et al., *The prevalence and severity of persistent ambiguity in software requirements specifications*, Science of Computer Programming, 2020 — https://www.sciencedirect.com/science/article/pii/S0167642320300824
- Rempel & Mäder, *Preventing Defects: The Impact of Requirements Traceability Completeness on Software Quality*, IEEE TSE, 2016 — https://ieeexplore.ieee.org/document/7723818/
- Frattini/Montgomery et al., requirements-quality mapping study + harmonized theory, Requirements Engineering journal, 2021/2023 — https://link.springer.com/article/10.1007/s00766-021-00367-z · https://link.springer.com/article/10.1007/s00766-023-00405-y
- Aleithan et al., *SWE-Bench+: Enhanced Coding Benchmark for LLMs*, arXiv:2410.06992, 2024
- *Does SWE-Bench-Verified Test Agent Ability or Model Memory?*, arXiv:2512.10218, 2025
- *SWE-Bench Pro*, arXiv:2509.16941, 2025
- *An Empirical Study on Failures in Automated Issue Solving*, arXiv:2509.13941, 2025
- *MIRAGE-Bench* (agentic hallucination taxonomy), arXiv:2507.21017, 2025
- Zhang et al., *RepoCoder*, arXiv:2303.12570, EMNLP 2023
- *Repoformer* (selective retrieval), arXiv:2403.10059, 2024
- METR, *Measuring the Impact of Early-2025 AI on Experienced OSS Developer Productivity*, arXiv:2507.09089 / metr.org, 2025
- Parasuraman & Manzey, *Complacency and Bias in Human Use of Automation*, Human Factors, 2010 — https://journals.sagepub.com/doi/10.1177/0018720810376055
- McIntosh et al., *The Impact of Modern Code Review Practices on Software Quality*, EMSE, 2016

*This file is a living rationale. When a design choice changes, note here what evidence supports (or undercuts) it.*

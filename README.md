# SDD — Spec-Driven Development framework for AI agents

A generic, domain-agnostic framework that lets AI coding agents (Claude, Cursor, Copilot,
and others) work on **brownfield codebases** under **human governance**: spec before code,
patterns over invention, protected areas with real gates, and honest uncertainty.

Drop it into any repository. Nothing here is tied to a specific company, domain, or stack.

## Instalação (genérico entre ferramentas)

A fonte canônica dos comandos/regras é **`framework/`** (neutra). Um instalador materializa o layout
da sua ferramenta — **não** está preso ao Windsurf:

```bash
bash install.sh --<tool>    # macOS/Linux ou Git Bash
```
```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Tool <tool>   # Windows
```

**Ferramentas suportadas:** `claude` · `windsurf` · `cursor` · `opencode` · `copilot` · `cline` · `roo` · `aider`.
Cada uma gera o layout próprio (ex.: `.claude/`+`CLAUDE.md`, `.github/prompts/`, `.clinerules/`, `CONVENTIONS.md`…).
O alvo `--claude` também instala **hooks pre/post** determinísticos (Python). Mapeamento completo e detalhes:
[`framework/README.md`](framework/README.md). Edite sempre em `framework/`, nunca nas pastas geradas.

## How to proceed → run `/sdd`

One command is the front door:

```
/sdd
```

`/sdd` (the **conductor**) assesses the repo, asks what you want, and runs the whole pipeline
step by step — stopping only at the normal approvals. From a fresh repo it takes you all the
way through:

```
/sdd
 ├─ not calibrated?  → runs /sdd-init   (detect stack, ask domain/compliance, fill placeholders)
 ├─ not bootstrapped? → /bootstrap-constitution → /bootstrap-brownfield
 └─ then asks what you want:
      • feature from a ticket   → /roadmap-create-spec  → … → implement
      • conform to the standard → /audit-against-standard
      • an objective / symptom  → /objective-to-sdd   ("make it faster", "update the libs", "secure it")
      • continue in-progress work
      →  spec → plan → tasks → [you approve] → implement → validate
```

Nothing touches code without your approval; `/roadmap-implement` is the only code-changing step.

## Where things are

| File / dir | What it is |
|---|---|
| **`framework/docs/QUICK-START.md`** | **Start here for humans** — the pipeline written out, cheat sheet, troubleshooting |
| `framework/docs/FRAMEWORK-REFERENCE.md` | Full reference — every workflow, rule, and artifact explained |
| `AGENTS.md` | Project context loaded each session (calibrated per repo by `/sdd-init`) |
| `EVIDENCE.md` | Why the framework is designed this way — grounded in research, honest about what's proven |
| `framework/commands/` | The 27 slash-command workflows (neutral source) |
| `framework/rules/` | Always-on governance (principles, checkpoints) |
| `framework/hooks/` | Deterministic pre/post hooks in Python (Claude Code; `scope_guard`, `compile_check`) |
| `install.sh` · `install.ps1` | Materialize `framework/` into your tool's layout (8 tools: claude, windsurf, cursor, opencode, copilot, cline, roo, aider) |
| `skills/` | Bootstrap/analysis skills (patterns, glossary, protected-areas) |
| `reference/` | The central **reference standard** + `objectives/` packs (empty until you populate it) |
| `dependencies.example.yaml` | Schema for the project registry (the real one is discovery-generated) |

## The three entry points (all reachable via `/sdd`)

- **Ticket** → `/roadmap-create-spec`
- **Structural standard** → `/audit-against-standard`
- **Objective / symptom** → `/objective-to-sdd`

All converge on **spec → plan → tasks → implement → validate**.

---

New here? Install for your tool (see above), then run **`/sdd`** and follow what it asks. For the details,
read [`framework/docs/QUICK-START.md`](framework/docs/QUICK-START.md).

# framework/ — fonte neutra do SDD (uma origem, qualquer ferramenta)

O conteúdo do framework (prompts) é genérico. O que muda entre ferramentas é só a **embalagem**
(onde os arquivos ficam + frontmatter). Por isso a fonte canônica fica aqui, neutra, e um
**instalador** materializa o layout certo por ferramenta. **Edite sempre aqui**, nunca nas pastas geradas.

```
framework/
├─ commands/   27 .md  — os comandos/workflows (frontmatter: description)
├─ rules/       2 .md  — regras always-on (frontmatter: description + trigger)
├─ scripts/            — helpers (scan-neighbors.*)
└─ docs/               — QUICK-START.md, FRAMEWORK-REFERENCE.md
```

## Instalar

```bash
bash install.sh --<tool>     # tool: claude|windsurf|cursor|opencode|copilot|cline|roo|aider   [--dest <projeto>]
```
```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Tool <tool>   # mesmos nomes          [-Dest <projeto>]
```

## O que o instalador faz por ferramenta

| | commands | rules always-on | scripts |
|---|---|---|---|
| **Claude Code** | `.claude/commands/*.md` | **concatena em `CLAUDE.md`** (Claude não tem regra por-arquivo) | `.claude/scripts/` |
| **Windsurf** | `.windsurf/workflows/*.md` | `.windsurf/rules/*.md` (`trigger: always_on`) | `.windsurf/scripts/` |
| **Cursor** | `.cursor/commands/*.md` | `.cursor/rules/*.mdc` (`alwaysApply: true`) | `.cursor/scripts/` |
| **OpenCode** | `.opencode/commands/*.md` | bloco gerido no **`AGENTS.md`** (instruções nativas; preserva o seu conteúdo) | `.opencode/scripts/` |
| **GitHub Copilot** | `.github/prompts/*.prompt.md` | `.github/copilot-instructions.md` | `.github/scripts/` |
| **Cline** | `.clinerules/workflows/*.md` | `.clinerules/*.md` | `.clinerules/scripts/` |
| **Roo Code** | `.roo/commands/*.md` | `.roo/rules/*.md` | `.roo/scripts/` |
| **Aider** | `.aider/commands/*.md` (prompts p/ `/read`¹) | **`CONVENTIONS.md`** (`aider --read`) | `.aider/scripts/` |

¹ Aider não tem slash-command custom em markdown — os comandos ficam como prompts para `/read` manual; as regras (`CONVENTIONS.md`) são nativas.

**Fora do modelo markdown (não suportados por ora):** Gemini CLI (comandos em TOML, `.gemini/commands/*.toml`) e
Codex CLI (regras via `AGENTS.md` como o OpenCode; prompts são globais `~/.codex/prompts` e deprecados).

## Hooks pre/post determinísticos (só Claude Code)

Além da governança por prompt, o alvo **`--claude`** também instala **hooks em Python** (zero speclok/Java)
que o modelo não consegue desobedecer. Fonte em `framework/hooks/`:

- **`scope_guard.py`** (PreToolUse) — bloqueia (exit 2) edição fora dos `arquivos_permitidos` da task ativa.
- **`compile_check.py`** (PostToolUse) — roda `build.command` do config e devolve os primeiros erros ao agente.

O instalador gera `.sdd/hooks/` + `.sdd/config.yaml` (de `sdd.config.example.yaml`) + `.sdd/current-task` +
o bloco `hooks` no `.claude/settings.json` (se já existir um, grava `settings.sdd.json` para você mesclar).

**Dormente e fail-open por padrão:** sem task ativa → `scope_guard` só avisa (modo `warn`); sem `build.command`
→ `compile_check` é no-op. Para armar: escreva o id da task em `.sdd/current-task`, crie `.sdd/tasks/<id>.yaml`
com `arquivos_permitidos`, e preencha `build.command`. Requer **PyYAML** (`pip install pyyaml`); sem ele os hooks
caem em modo seguro (no-op). Hooks são específicos do Claude Code — as outras 7 ferramentas ficam na governança por prompt.

> **Referências `/comando` entre arquivos** (ex.: `/sdd`, `/roadmap-plan`) **não precisam ser reescritas**:
> o nome do comando vem do nome do arquivo, que é preservado em todos os alvos — `sdd.md`/`sdd.prompt.md` → `/sdd`.

Além disso, as referências a `.windsurf/...` dentro dos corpos são reescritas pro caminho do alvo.

## Por que não symlink / renomear

Não resolve: o Claude usa a subpasta `commands/` (não `workflows/`), as regras do Claude são um
`CLAUDE.md` único (não arquivos com flag), e symlink no Windows exige Developer Mode. O instalador
trata essas diferenças — um `cp`/rename não trata.

> As pastas `.claude/` · `.windsurf/` · `.cursor/` são **artefatos gerados** — não edite nem versione;
> regenere com o instalador.

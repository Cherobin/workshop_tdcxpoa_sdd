# SDD Quick Start

Guia rápido de uso do framework SDD. Para a documentação completa, veja `README.md`.

## Começando do zero (passo a passo) — nunca usei, e agora?

> Faça UMA vez por máquina. Copie e cole. Se travar em algum passo, pare e peça ajuda antes de seguir.

**Pré-requisitos**
1. Uma ferramenta de IA de código: **Claude Code**, Cursor, Windsurf, OpenCode, GitHub Copilot, Cline, Roo ou Aider.
2. **Git** instalado. No Windows, isso te dá o **Git Bash** (usado pelo `install.sh`).
3. **Opcional** — só se quiser os *hooks* pre/post (gates que bloqueiam edição fora do escopo, no Claude Code):
   **Python 3** + PyYAML (`pip install pyyaml`). **Pode pular:** sem isso, os comandos `/sdd` funcionam
   normalmente — só os hooks ficam desligados (modo seguro, não quebra nada).

**Passo 1 — pegue o framework**
```bash
git clone <url-do-repositorio> sdd
cd sdd
```
*(Ou baixe o .zip, extraia, e abra um terminal dentro da pasta.)*

**Passo 2 — instale para a SUA ferramenta** (troque `claude` pelo que você usa)
```bash
bash install.sh --claude     # macOS/Linux ou Git Bash no Windows
```
```powershell
# Windows PowerShell — o -ExecutionPolicy Bypass evita o erro "execução de scripts foi desabilitada":
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Tool claude
```
> Opções: `claude` · `windsurf` · `cursor` · `opencode` · `copilot` · `cline` · `roo` · `aider`.
> Ele cria as pastas/arquivos que a sua ferramenta entende (ex.: `.claude/commands/` + `CLAUDE.md`).

**Passo 3 — reinicie a ferramenta de IA** (feche e abra), para ela carregar os comandos novos.

**Passo 4 — rode o primeiro comando**: digite **`/sdd`** no chat da ferramenta e siga o que ele perguntar.

Pronto — o resto deste guia é o que acontece a partir do `/sdd`. ⤵

### Usar no SEU projeto (não só testar)

Os passos acima instalam o SDD **na própria pasta do framework** (bom para experimentar). Para usar no
**seu repositório de verdade**, aponte o instalador para ele com `--dest`:

```bash
bash install.sh --claude --dest /caminho/do/seu-projeto
```
```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Tool claude -Dest C:\caminho\do\seu-projeto
```
Isso cria as pastas da ferramenta (ex.: `.claude/`, `CLAUDE.md`) **dentro do seu projeto**. Depois, abra a
ferramenta de IA nesse projeto e rode `/sdd`. *(Alternativa: copie a pasta `framework/` + `install.sh` para
dentro do seu projeto e rode lá mesmo.)*

### Manter: atualizar · trocar de ferramenta · remover

- **Atualizar** (puxou uma versão nova do framework): rode o `install` de novo — as pastas geradas são
  sobrescritas. Edite sempre em `framework/`, **nunca** nas pastas geradas.
- **Trocar/adicionar ferramenta:** rode o `install` com outro alvo (ex.: `--cursor`). Elas convivem.
- **Remover:** apague as pastas geradas (`.claude/`, `.windsurf/`, `.cursor/`, `.opencode/`, `.clinerules/`,
  `.roo/`, `.aider/`, `.github/prompts/`) e os arquivos (`CLAUDE.md`, `CONVENTIONS.md`). Nada mais fica para trás.

### Deu erro na instalação?

| Erro | Causa / solução |
|------|-----------------|
| `bash: command not found` (Windows) | Instale o **Git** (traz o Git Bash), ou use a versão **PowerShell** do comando |
| `execução de scripts foi desabilitada` (PowerShell) | Use a forma com `-ExecutionPolicy Bypass` mostrada acima |
| `python: command not found` ao rodar hooks | Instale **Python 3** e `pip install pyyaml` — ou ignore (hooks são opcionais) |
| `/sdd` não aparece na ferramenta | **Reinicie** a ferramenta de IA após instalar; confira que instalou no projeto certo (`--dest`) |

---

## Não sabe por onde começar? Um comando: `/sdd`

```
/sdd   → conductor: avalia o estado, pergunta o que você quer, e conduz TUDO passo a passo
         (com checkpoints). Se o repo não estiver calibrado, ele roda /sdd-init sozinho.
```

**`/sdd` é a porta da frente única.** Ele leva um repo do zero até a validação: calibra →
bootstrap → pergunta o que fazer (ticket / padrão / objetivo / continuar) → executa a sequência
parando nas aprovações.

- `/sdd-init` existe separado só se você quiser **calibrar sem conduzir** (roda 1x por repo).
- O resto deste guia é o que o `/sdd` faz por baixo — útil se você quiser rodar na mão.

## Conceito em 30 segundos

```
SETUP (uma vez)                 PORTA DE ENTRADA              PIPELINE COMUM
───────────────                 ────────────────              ──────────────
bootstrap-*        ┐            A) ticket ─────┐
build-reference    ┼──prereq───▶ B) padrão ────┼──▶ spec ─▶ plan ─▶ tasks ─▶ implement ─▶ validar
(objectives prontos)┘           C) objetivo ───┘
```

- **Fonte da verdade é o código**, não o ticket.
- **Nada implementa sem aprovação**: `roadmap-implement` é o único que toca no código.
- **3 portas de entrada** convergem no mesmo pipeline (spec → plan → tasks → implement).

---

## Fase 0 — Setup por projeto (uma vez)

```
0. /sdd-init                      → calibra o framework ao repo (stack/domínio/compliance,
                                     preenche placeholders do AGENTS.md, scaffold docs/sdd/)
1. /bootstrap-constitution        → docs/sdd/constitution.md          (princípios)
2. /bootstrap-brownfield          → pattern-catalog + glossary + protected-areas
3. /bootstrap-coding-conventions  → docs/sdd/coding-conventions.md
4. /bootstrap-select-examples     → docs/sdd/examples/                (exemplos canônicos)
      └─ /bootstrap-generate-examples   (só p/ padrões sem exemplo real)
5. (opcional) /bootstrap-business-rules → /validate-business-rules    (regras de negócio)
```

**Atalhos multi-projeto:**
- `/bootstrap-multi-project` — descobre os projetos do workspace (auto-scan de build manifest) e roda o bootstrap em cada um
- `/auto-sdd-bootstrap` — bootstrap completo + spec a partir de um ticket

Tempo: ~2–4 h por projeto (executar uma vez).

## Fase 0.5 — Padrão de referência (org, uma vez)

```
6. /build-reference-standard      → reference/   (golden standard, extraído de um projeto bom)
```
> `reference/objectives/` já vem pronto (performance, security, reliability, cost).

---

## Fase 1 — Escolha a porta de entrada

**A) Tenho um ticket concreto** ("adicionar endpoint X")
```
/validate-ticket-quality   → score ≥ 60? (senão, devolve o ticket)
/roadmap-create-spec       → docs/sdd/specs/{id}/spec.md
```

**B) Quero conformar ao padrão** ("esse projeto segue nosso jeito?")
```
/audit-against-standard    → relatório de desvios + gera spec/plan/tasks (para antes de implementar)
```

**C) Tenho um objetivo/sintoma** ("a aplicação está lenta")
```
/objective-to-sdd          → diagnóstico + gera spec/plan/tasks (para antes de implementar)
```

> **B e C já geram spec→plan→tasks** e param no checkpoint de aprovação. **A** você toca o pipeline na mão (abaixo).

---

## Fase 2 — Pipeline comum

**Só para a porta A (ticket):**
```
/spec-delta-markers        → delta ≥ 50%? (marca ADDED/MODIFIED/REMOVED)
/validate-spec-size        → grande demais? recomenda split
/roadmap-plan              → plan.md
/roadmap-tasks             → tasks.md
```

**Todas as portas convergem aqui:**
```
[APROVAÇÃO HUMANA]              ← revê o spec/plan/tasks
/roadmap-implement             → ÚNICO que mexe no código (1 task por vez, checkpoints)
/validate-implementation       → conforme patterns/constitution/protected-areas?
/validate-artifact-staleness   → o código novo deixou algum artifact desatualizado?
/compare-spec-vs-implementation → implementou o que a spec pediu, sem extras?
```

---

## Sequência "feliz" condensada

```
# Setup (1x por projeto)
/bootstrap-constitution → /bootstrap-brownfield → /bootstrap-coding-conventions → /bootstrap-select-examples

# Padrão central (1x org)
/build-reference-standard

# Por demanda — escolha 1:
/roadmap-create-spec        (ticket)
/audit-against-standard     (padrão)
/objective-to-sdd           (objetivo)

# Fechar (todas)
[revisar] → /roadmap-implement → /validate-implementation → /validate-artifact-staleness
```

---

## Estrutura de arquivos

```
sdd-eld/                          # o framework (genérico, dropável em qualquer projeto)
├── AGENTS.md                     # contexto do projeto (placeholders calibráveis)
├── dependencies.example.yaml     # schema do registry (o real é gerado por descoberta)
├── reference/                    # PADRÃO DE REFERÊNCIA central (golden standard)
│   ├── README.md
│   └── objectives/               # pacotes de objetivo (performance, security, reliability, cost)
├── shared/glossary.md            # vocabulário compartilhado
├── skills/                       # 3 skills (patterns, glossary, protected-areas)
├── install.sh · install.ps1      # instalam o framework na sua ferramenta
└── framework/                    # FONTE NEUTRA (edite aqui)
    ├── commands/                 #   os 27 workflows (viram /comandos)
    ├── rules/                    #   governança always-on
    ├── hooks/                    #   hooks pre/post em Python (Claude Code)
    ├── scripts/ · docs/

docs/sdd/                         # gerado DENTRO de cada projeto consumidor
├── constitution.md · glossary.md · pattern-catalog.md · protected-areas.md
└── specs/{feature-id}/
    ├── spec.md                   # o que e por quê
    ├── plan.md                   # como implementar
    └── tasks.md                  # passos atômicos
```

---

## 5 Regras de ouro

1. **Código é source of truth** — não o ticket
2. **Spec antes de código** — sempre
3. **1 task por vez** — não faz batch
4. **Checkpoint em protected areas** — sempre validar antes de modificar
5. **Nada implementa sem aprovação** — `roadmap-implement` é o único que toca no código

## Checkpoints obrigatórios (você será parado em)

1. **Protected Area** — antes de modificar arquivo sensível (RESTRICTED → pedir aprovação; FORBIDDEN → não proceder)
2. **Operação destrutiva** — antes de deletar/modificar irreversível (explicar o quê + recovery)
3. **Conflito entre artifacts** — não escolher lado silenciosamente
4. **Spec incompleta** — propor interpretações, não inventar
5. **Entre fases** — aguardar aceitação antes de seguir

> `scan-neighbors` (`.sh`/`.ps1`/`.bat`) roda automático dentro de `roadmap-create-spec` e `roadmap-implement` para detectar trabalho paralelo — você não chama à mão.

---

## Troubleshooting rápido

| Problema | Solução |
|----------|---------|
| Score do ticket < 60 | Devolver o ticket para clarificação |
| Spec delta ratio < 50% | Adicionar mais ADDED/MODIFIED/REMOVED |
| Protected area RESTRICTED | Pedir aprovação, aguardar |
| Conflito detectado (scan-neighbors) | Coordenar com o outro dev |
| Objetivo sem pacote correspondente | Criar um pacote em `reference/objectives/` |
| Auditoria contra padrão vazio | Rodar `/build-reference-standard` primeiro |

## Casos especiais

**Mudança trivial** (typo, formatação): não precisa de spec completa; commit de uma linha; checkpoints ainda valem.

**Emergência** (hotfix): checkpoints 1–4 obrigatórios; checkpoint 5 (entre fases) pode ser relaxado; documentar pós-fato.

**Multi-feature spec**: `/validate-spec-size` recomenda split.

---

**Lembre-se:** o overhead do SDD compensa — menos rework, mais rastreabilidade. Comece pelo setup, escolha a porta de entrada certa, e deixe o pipeline convergir.

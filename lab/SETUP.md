# SETUP — pré-voo do workshop (5 min antes de começar)

Faça isto **uma vez, antes da sessão**. O repositório do workshop já vem com o lab
montado; você só instala o agente e confere o smoke test.

> **O SDD é um comando só: `/sdd`.** Depois do setup, é ele que conduz tudo
> (spec → plan → tasks → implement → validate). Não precisa decorar os outros 26.

## Duas trilhas (por que existem)

| Papel | Agente | Por quê |
|---|---|---|
| **Você (participante)** | **OpenCode + modelo free** (DeepSeek V4.1 Flash Free) | Grátis e acessível. Roda o pipeline na mão: spec → plan → implement |
| **Instrutor (demo)** | **Claude Code** | Só o Claude Code dispara os **hooks determinísticos** — é nele que o `scope_guard` **bloqueia** `item.py` (exit 2). Esse é o clímax, e é **demonstrado**, não feito por cada um |

> ⚠️ **Por que o bloqueio não acontece na sua máquina:** hook Pre/PostToolUse é um
> recurso do Claude Code. No OpenCode a área protegida vira **regra no prompt**
> (`AGENTS.md`), sem trava. O exit-2 determinístico você vê na demo do instrutor.

---

## 1. Pré-requisitos (na sua máquina)

| # | Precisa | Como | Checar |
|---|---|---|---|
| 1 | **OpenCode** (v2) | Linux/macOS: `curl -fsSL https://opencode.ai/v2/install \| bash` · Windows: `npm install -g @opencode/cli` | `opencode --version` |
| 2 | **Escolher um modelo free** | abra o `opencode` e rode **`/connect`** → escolha **DeepSeek V4.1 Flash Free** (OpenCode Zen, **sem cartão, sem API key**). 1ª vez pode pedir conta grátis em `opencode.ai/auth` | o modelo aparece no rodapé |
| 3 | **Python ≥ 3.10** (pros testes do lab) | já vem na maioria dos SOs | `python --version` |
| 4 | **O repo do workshop** | `git clone https://github.com/Cherobin/workshop_tdcxpoa_sdd` e `cd` nele | você está dentro da pasta |

> **Instrutor também precisa de:** Claude Code autenticado (+ crédito de API) **e**
> `pip install pyyaml` (os hooks usam YAML). Pré-requisitos extras só da demo.

---

## 2. O harness já vem instalado — quando precisar reinstalar

O lab do workshop já traz o layout pronto (`.opencode/` pro aluno; `.claude/` + `.sdd/`
pra demo). Se precisar materializar do zero num projeto novo (ex.: Conduit):

```powershell
# Windows — trilha do aluno (OpenCode)
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Tool opencode -Dest lab\realworld
# trilha da demo (Claude Code, com hooks)
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Tool claude   -Dest lab\realworld
```
```bash
# macOS/Linux ou Git Bash
bash install.sh --opencode lab/realworld      # aluno
bash install.sh --claude   lab/realworld      # demo (hooks)
```

**Reinicie o agente** depois do install pra ele carregar os comandos.

> O install também materializa os **objective packs** em `reference/objectives/`
> (built-in: performance, security, maintainability, …) — é o checklist que o
> `/objective-to-sdd` consome no Bloco 2. O lab do aluno já vem com eles em
> `lab/realworld/reference/objectives/`; a ponte do Bloco 2 os leva pro Gilded Rose.

---

## 3. Smoke test — 30 s pra garantir que funciona (faça ANTES da plateia)

Dentro de `lab/gilded-rose/`:

```bash
# a) baseline verde — rede de segurança (vale nas duas trilhas)
python -m unittest discover -s python/tests -t python      # espere: OK

# b) o agente responde? abra o OpenCode e rode:
/sdd                                                        # deve conduzir o pipeline
```

**Só na demo (Claude Code):** confirme que o gate morde —
```bash
cat .sdd/current-task           # espere: T-conjured  (gate ARMADO)
# peça ao Claude pra editar python/item.py → scope_guard RECUSA (exit 2)
# editar python/gilded_rose.py → liberado
```

Se (a) dá `OK`, o `/sdd` aparece no OpenCode, e no Claude o `item.py` é **bloqueado**,
está pronto.

### Armar / desarmar o gate (só importa na demo Claude Code)
```bash
: > .sdd/current-task                  # esvazia → modo warn (avisa, não bloqueia)
echo T-conjured > .sdd/current-task    # rearma
```

---

## 4. Comparar com o gabarito (`expected/`)

Cada lab tem `docs/sdd/expected/` como **referência** — confira os **pontos-chave**,
não um diff byte a byte (saída de LLM varia a cada run):

```bash
git diff --no-index docs/sdd/bootstrap-report.md docs/sdd/expected/bootstrap-report.md
```

No Gilded Rose, os 4 artefatos (`constitution`, `pattern-catalog`, `glossary`,
`protected-areas`) ficam direto em `docs/sdd/` porque o loop os exige de input —
só o `bootstrap-report.md` está em `expected/`.

---

### Problemas comuns

- **`python: command not found`** → tente `python3`; ajuste o mesmo em `.sdd/config.yaml` (`build.command`).
- **Comando `/sdd` não aparece** → você não reiniciou o agente depois do install; confirme que existe `.opencode/commands/sdd.md` na pasta do lab.
- **"Nenhum modelo / no model configured"** → rode `/connect` e selecione o DeepSeek Free (passo 2).
- **Esperava o bloqueio e não veio** → você está no OpenCode (sem hooks, por design); o exit-2 é a demo em Claude Code. Na demo, cheque se `.sdd/current-task` tem `T-conjured`.
- **`ModuleNotFoundError: yaml`** (só na demo) → `pip install pyyaml`.

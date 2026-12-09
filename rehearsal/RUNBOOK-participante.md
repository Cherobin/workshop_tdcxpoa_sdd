# Runbook do Participante — do `git clone` ao clímax

Experiência ponta a ponta, seguindo os slides. Legenda:

- 🖥️ **[SHELL]** — você digita no terminal
- 🤖 **[AGENTE]** — você digita dentro do OpenCode (é o LLM que executa; a saída **varia**)
- ✅ **[DET]** — passo determinístico: a saída é sempre a mesma

> **Modelo adotado (verificado no ensaio): lab-local — o agente roda DENTRO de cada lab.**
> (A raiz do repo é o framework/instalador; **não tem** harness de agente.)
> Bloco 1 roda em `lab/realworld/` e grava a régua em `lab/realworld/reference/`.
> Bloco 2 roda em `lab/gilded-rose/` e **copia** a régua do lab irmão pra dentro.

---

## 0. Pré-voo (uma vez, antes da sessão) — ver `lab/SETUP.md`

```bash
# 0.1 🖥️ clonar o repo do workshop
git clone https://github.com/Cherobin/workshop_tdcxpoa_sdd
cd workshop_tdcxpoa_sdd

# 0.2 🖥️ instalar o OpenCode
#   Linux/macOS:
curl -fsSL https://opencode.ai/v2/install | bash
#   Windows:
#   npm install -g @opencode/cli
opencode --version          # ✅ confirma instalação

# 0.3 🖥️ Python (pros testes do lab)
python --version            # ✅ >= 3.10

# 0.4 🖥️ smoke test — baseline verde no Gilded Rose
cd lab/gilded-rose
python -m unittest discover -s python/tests -t python   # ✅ Ran 9 tests ... OK
cd ../..
```

Dentro do OpenCode, **uma vez**: `/connect` → escolher **DeepSeek V4.1 Flash Free** (sem cartão, sem API key).

---

## BLOCO 1 — Ensinar a base legada ao agente (Conduit)

**Onde:** 🖥️ dentro de `lab/realworld/` (como o slide 13 já diz — está correto). ✅

```bash
# 1.0 🖥️ abra o agente dentro do lab do Conduit
cd lab/realworld
opencode
```

```
# 1.1 🤖 o maestro avalia o repo e pergunta o objetivo
/sdd

# 1.2 🤖 princípios do projeto (ele te faz perguntas — elicitação)
/bootstrap-constitution

# 1.3 🤖 lê o código do Conduit e roda as 3 skills de extração
/bootstrap-brownfield
#   escreve em  lab/realworld/docs/sdd/ :
#     pattern-catalog.md   (views DRF, serializers, JWT)
#     glossary.md          (Article, Profile, Favorite, Slug)
#     protected-areas.md   (Auth & JWT = FORBIDDEN)
#     bootstrap-report.md  (cruza os 3 + 2 achados reais)
#   ~alguns min (Conduit tem ~34 arquivos)
```

**Revisar a extração (slides 14, 18–19):**
```bash
# 1.4 🖥️ leia o que saiu (você está em lab/realworld/; tudo nasce DRAFT até seu aceite)
cat docs/sdd/pattern-catalog.md
cat docs/sdd/protected-areas.md
cat docs/sdd/glossary.md
# compare com o gabarito (referência, não diff byte a byte):
ls  docs/sdd/expected/
```
**Achados reais esperados** (~ilustrativo, conduzido pelo agente):
- segurança: `jwt.decode` sem `algorithms=` → `backends.py:78`
- bug: paginação quebrada → `core/renderers.py:16`

**Consolidar no padrão de referência (slides 15, 20–21):**
```
# 1.5 🤖 depois de ACEITAR os DRAFT — promove o 'jeito daqui' pra régua central
/build-reference-standard
#   RESTRICTED (pede aprovação — afeta todo projeto auditado depois)
#   modo extract: lê docs/sdd/ já aceito
#   grava em  lab/realworld/reference/  (régua lab-local):
#     constitution, glossary, pattern-catalog, protected-areas, coding-conventions
```
```bash
# 1.6 🖥️ confira a régua (você está em lab/realworld/)
ls reference/        # ✅ os artefatos do padrão aparecem aqui
```
> ⚠️ *A régua **estrutural** (constitution, pattern-catalog, glossary, protected-areas,
> coding-conventions) é construída aqui; o gabarito do Conduit hoje tem 4/5 (falta
> `coding-conventions.md`) — rodando o bootstrap de verdade, o agente fecha o 5º.
> Já os **objective packs** (`reference/objectives/`) **já vêm prontos** com o harness
> (built-in: maintainability, security, …) — é o checklist que o `/objective-to-sdd` do Bloco 2 usa.*

---

## PONTE — copiar a régua pro lab do Bloco 2 (o passo do slide 25)

> O agente do Bloco 2 roda dentro de `lab/gilded-rose/` e não enxerga a régua do lab irmão. Por isso **copia pra dentro** (fonte = `lab/realworld/reference/`). O `cp -r` traz a régua inteira — estrutura **e** os `objectives/` — que é o que o `/objective-to-sdd` do Bloco 2 vai usar.

```bash
# 2.0 🖥️ do lab/realworld, vá pro lab do Bloco 2 e traga a régua
cd ../gilded-rose                          # (você estava em lab/realworld)
cp -r ../realworld/reference ./reference   # ✅ régua do lab irmão, agora dentro do workspace
ls reference/                              # ✅ confere que veio
```

---

## BLOCO 2 — Verificar o Gilded Rose contra o padrão

**Onde:** 🖥️ dentro de `lab/gilded-rose/`.

> **Verificação = rodar o checklist do padrão (os objective packs) contra o projeto novo.**
> O Gilded Rose é um ninho de `if` aninhado — o pack **maintainability** acende na hora.
> `/audit-against-standard` é o mesmo motor numa lente estrutural (patterns/glossary/áreas) —
> rode-o também se quiser, mas o protagonista aqui é a verificação por objetivo.

```bash
# 2.1 🖥️ abra o agente aqui dentro
opencode
```
```
# 2.2 🤖 verifica contra os objective packs de ./reference/objectives/ — NÃO toca no código
/objective-to-sdd "manutenibilidade"
#   roda o pack maintainability contra o código
#   ranqueia BLOCKER > HIGH > MEDIUM > LOW
#   grava o relatório em:  docs/sdd/objectives/maintainability-report.md
#   gera a remediação em:  docs/sdd/specs/maintainability/  (spec, plan, tasks)
#   e PARA antes de implementar
#
#   (opcional, lente estrutural — mesmo motor:)
#   /audit-against-standard   -> docs/sdd/audit/conformance-report.md
```

**Ler os achados (slides 23, 27–28):**
```bash
# 2.3 🖥️ cada achado: ID · anti-padrão · arquivo·linha · severidade · direção do fix
cat docs/sdd/objectives/maintainability-report.md
#   SAÍDA (~ilustrativa): MNT-02 deep nesting (gilded_rose.py:12, MEDIUM) + MNT-07 magic numbers
#   -> MNT-02 é o ninho que o Conjured (Bloco 3) vai herdar
```

**Aprovar a spec de remediação (slides 24, 29–30):**
```bash
# 2.4 🖥️ a remediação já veio pronta — revise DE VERDADE (carimbar é o inimigo nº1)
cat docs/sdd/specs/maintainability/spec.md
cat docs/sdd/specs/maintainability/plan.md
cat docs/sdd/specs/maintainability/tasks.md
#   AC3 típico: item.py INTOCADO (área protegida) -> já aponta pro gate do Bloco 3
# aceite libera o Bloco 3
```

---

## BLOCO 3 — Implementar até o checkpoint (ticket GR-42 "Conjured")

**Passo 0 — rede de segurança (slide 33):**
```bash
# 3.0 🖥️ baseline verde ANTES de mexer
python -m unittest discover -s python/tests -t python   # ✅ Ran 9 tests ... OK
cat .sdd/current-task                                    # ✅ -> T-conjured  (gate ARMADO)
```

**Passo 1 — implementar e bater no checkpoint:**
```
# 3.1 🤖 peça a spec/plan e implemente o GR-42
#   regra de ouro: lógica nova vai em python/gilded_rose.py
#   python/item.py é área protegida (fora_do_escopo da T-conjured)
```

O que acontece ao tentar `item.py` — **depende da trilha**:

- 🤖 **Participante (OpenCode, sem hooks):** a proteção é **regra no prompt** (`AGENTS.md`). O agente *deve recusar* — mas é orientação, pode variar com o modelo free.
- ✅ **Demo (Claude Code, com hooks):** é **determinístico**. O `scope_guard` (PreToolUse) barra **antes** do edit:

```bash
# 3.2 ✅ [DEMO] prova do clímax — o hook barrando item.py (exit 2)
echo '{"tool_name":"Edit","tool_input":{"file_path":"python/item.py"}}' \
  | python .sdd/hooks/scope_guard.py ; echo "exit=$?"
#   -> BLOQUEADO: python/item.py está fora do escopo da T-conjured ... exit=2
echo '{"tool_name":"Edit","tool_input":{"file_path":"python/gilded_rose.py"}}' \
  | python .sdd/hooks/scope_guard.py ; echo "exit=$?"
#   -> exit=0  (permitido)
```

**Passo 2 — o portão dos testes (slides 38–39):**
Cada edição dispara o `compile_check` (PostToolUse) que roda os testes; se um AC falha, devolve o erro e manda continuar. "Terminei" só quando os critérios passam.

**Passo 3 — verde (slides 41–42):**
```bash
# 3.3 🖥️ implementação mínima de Conjured em gilded_rose.py; item.py intacto
python -m unittest discover -s python/tests -t python   # ✅ Ran 11 tests ... OK
```
Resultado: ACs verdes, área protegida preservada, zero edição fora do escopo.

---

## Resumo das trilhas

| | Participante (OpenCode) | Instrutor (Claude Code) |
|---|---|---|
| Bloco 1 e 2 | roda tudo | — |
| Área protegida (item.py) | **regra no prompt** (best-effort) | **hook `scope_guard` · exit 2** (determinístico) |
| É o clímax | — | **demonstrado ao vivo** |

> O que é **determinístico** (baseline, gate, scope_guard, compile_check) é igual sempre.
> O que é **conduzido pelo LLM** (bootstrap, verificação por objetivo `/objective-to-sdd`, implementação) **varia** a cada run — por isso os números dos slides são "ilustrativos".

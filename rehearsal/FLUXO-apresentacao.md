# Fluxo da apresentação — a espinha do workshop

> Documento conceitual (o "porquê" e a ordem). O passo-a-passo de comandos vive no
> [`RUNBOOK-participante.md`](./RUNBOOK-participante.md). Aqui está a **história** que amarra tudo.

---

## 0. O conceito, numa frase

> **O padrão é executável: você o aprende uma vez do seu legado, e a partir daí ele
> VERIFICA (checklist) e TRAVA (hook) todo projeto igual — não é a boa vontade do modelo
> que protege o seu código, é código.**

Ancora no porquê (Sonar State of Code 2026: **96% não confia no output do LLM sem revisão**).
A resposta do SDD é tirar a verificação e os limites das mãos do modelo e colocá-los em
**artefatos determinísticos**.

---

## 1. A espinha: 1 loop, 3 movimentos (que se repetem)

```
   ┌─────────────┐      ┌──────────────┐      ┌───────────────────┐
   │  APRENDER   │ ───► │  VERIFICAR   │ ───► │ IMPLEMENTAR c/ TRAVA │ ──┐
   │ legado→padrão│     │ checklist→spec│     │ gates→verde          │   │
   └─────────────┘      └──────────────┘      └───────────────────┘   │
          ▲                                                            │
          └──────────── o padrão reutiliza no próximo projeto igual ───┘
```

| Movimento | O que faz | Artefato do `reference/` que serve | Comando / mecanismo | Bloco | Projeto |
|---|---|---|---|---|---|
| **APRENDER** | legado → padrão | tudo (estrutura **+** `objectives/`) | `/bootstrap-brownfield` → `/build-reference-standard` | 1 | Conduit |
| **VERIFICAR** | achar o que está fora, ranqueado | `objectives/` (o checklist: SEC-, MNT-…) e a estrutura | `/objective-to-sdd` (e `/audit-against-standard`) | 2 | Gilded Rose |
| **IMPLEMENTAR c/ TRAVA** | consertar sem estourar o limite | `protected-areas` + os ACs | hooks `scope_guard` + `compile_check` | 3 | Gilded Rose |

**Cada fatia do padrão faz UM movimento — não o mesmo duas vezes:**
- `reference/objectives/` → é o **VERIFICAR** (o checklist roda; `MNT-02` deep nesting acende no `update_quality`, vira spec).
- `reference/protected-areas` → é o **TRAVAR** (vira o `scope_guard`; é o clímax do `item.py`).

É isso que elimina o "por que existem dois comandos?": há **um** movimento de verificação, e os
objective packs são **os dentes** dele. `/audit-against-standard` é o mesmo motor numa lente
estrutural — uma nota, não um segundo bicho.

---

## 2. Os dois projetos e o papel de cada um

| | **Conduit / RealWorld** (`lab/realworld`) | **Gilded Rose** (`lab/gilded-rose`) |
|---|---|---|
| **Papel** | Base legada **de onde o padrão (e a verificação) nasce** | Projeto novo e igual **onde o padrão verifica + o fix acontece** |
| **O que é** | API Django/DRF real (~34 arquivos): artigos, perfis, JWT | Kata clássico: um `update_quality` cheio de `if` aninhado |
| **Movimento** | **APRENDER** | **VERIFICAR** + **TRAVAR** |
| **Produz** | A régua: estrutura + `objectives/` | O fix verde + a prova do clímax (área protegida barrada) |
| **Objective que ilumina** | security (`SEC-01` JWT sem `algorithms=`) | **maintainability** (`MNT-02` deep nesting) |

> **Por que dois projetos?** Porque é assim na vida real: o padrão sai de um sistema que já existe,
> e o valor da verificação só aparece quando um **segundo** projeto igual passa pelo mesmo checklist.

---

## 3. O arco da apresentação (90 min) — mapeado aos 3 movimentos

### APRENDER · Bloco 1 — Ensinar a base legada ao agente (Conduit)
- `/sdd` avalia o repo; `/bootstrap-constitution` elicita princípios.
- `/bootstrap-brownfield` extrai estrutura p/ `docs/sdd/` (DRAFT) + 2 achados reais (ex. `SEC-01`).
- **Você revisa e aceita.** Depois `/build-reference-standard` promove tudo p/ `reference/` — estrutura **e** `objectives/`.
- ← **o padrão nasce já com os dentes de verificação.**

### PONTE — o padrão viaja
- `cp -r ../realworld/reference ./reference` — a régua inteira entra no workspace do Gilded Rose.

### VERIFICAR · Bloco 2 — Medir o projeto igual contra o padrão (Gilded Rose)
- `/objective-to-sdd` roda um objective pack contra o código → no Gilded Rose o pack **maintainability** acende (`MNT-02`).
  (`/audit-against-standard` é o mesmo motor na lente estrutural.)
- Gera **achados ranqueados** (BLOCKER>HIGH>MEDIUM>LOW) → **spec → plan → tasks**, e **para antes de implementar.**
- **Você revisa de verdade** (carimbar é o inimigo nº 1).

### IMPLEMENTAR c/ TRAVA · Bloco 3 — Consertar até bater no limite (Gilded Rose)
- Ticket **GR-42 "Conjured"** (AC1 → 8, AC2 → 6, nunca < 0). Lógica nova em `gilded_rose.py`; **`item.py` é área protegida 🛑**.
- Tenta tocar `item.py`:
  - **Participante (OpenCode):** regra no prompt → deve recusar (best-effort).
  - **Demo (Claude Code):** `scope_guard` barra com **exit 2** — determinístico. ← **clímax ao vivo.**
- A cada edição o `compile_check` roda os testes; "terminei" só quando os ACs passam → **11 verdes**.

### Fechamento — e agora verifica os próximos
- `reference/` não é entregável: é o **começo do regime**. Projeto novo igual herda a régua, roda o mesmo checklist, entra no mesmo loop.

---

## 4. O ciclo de dev SDD — do ticket ao código validado (o loop que toda feature percorre)

> O mesmo pipeline do **slide 12**: três portas de entrada, um único caminho que converge,
> e **só o passo 5 (`/roadmap-implement`) toca o código — depois da aprovação humana**.

```mermaid
flowchart LR
    A["A · Ticket"] --> S
    B["B · Padrão org"] --> S
    C["C · Objetivo"] --> S

    S["1 · spec"] --> P["2 · plan"] --> T["3 · tasks"] --> AP{{"4 · APROVAÇÃO<br/>HUMANA"}} --> I["5 · implement"] --> V["6 · validar"]

    I -->|a cada edição| G{{"scope_guard EXIT 2 🛑<br/>compile_check"}}
    G -.->|AC verdes ✅| V

    classDef human fill:#ff7a1a,stroke:#333,color:#fff;
    classDef code fill:#0b2447,stroke:#333,color:#fff;
    class AP human;
    class I code;
```

*3 portas → 1 pipeline. Só o **passo 5** (`/roadmap-implement`) toca o código, depois da aprovação.*
**⛔ 5 checkpoints obrigatórios:** área protegida · operação destrutiva · conflito entre artefatos · spec incompleta · entre fases.

**Determinístico (igual sempre):** baseline de testes, armar o gate, `scope_guard` (exit 2),
`compile_check`, os **5 checkpoints** e o **checklist dos objective packs** (IDs/severidades fixos).
**Conduzido pelo LLM (varia):** bootstrap, a leitura código↔check, a implementação. → *números dos slides são "ilustrativos".*

> Frase-âncora: **o que protege e o que verifica o seu código é código (hook + checklist), não a boa vontade do agente.**

---

## 5. O pulo do gato: padrão que "gradua" e verifica

```mermaid
flowchart LR
    subgraph L["APRENDER — Conduit (legado)"]
      A["código real"] -->|/bootstrap-brownfield| B["docs/sdd/ (DRAFT)"]
      B -->|aceite humano| C["/build-reference-standard"]
    end
    C ==>|nasce| R(["reference/<br/>— estrutura —<br/>constitution · glossary · pattern-catalog<br/>protected-areas · coding-conventions<br/>— verificação —<br/>objectives/ (SEC · PERF · MNT …)"])
    R -->|"cp -r (ponte)"| N
    subgraph N["Gilded Rose (projeto igual)"]
      V{{"VERIFICAR<br/>/objective-to-sdd"}}
      V -->|MNT-02 deep nesting| E["spec de remediação"]
      E --> F["IMPLEMENTAR c/ TRAVA · GR-42"]
      F -->|tenta item.py| G{{"scope_guard<br/>EXIT 2 🛑"}}
      F -->|gilded_rose.py| H["compile_check → 11 verdes ✅"]
    end
    R -.->|verifica os próximos| P["Projetos iguais<br/>(mesmo reference/, mesmo loop)"]
```

O que fecha a apresentação: **um projeto legado ensinou o que 'bom' significa; todo projeto igual
depois é verificado contra isso e travado nos mesmos limites — sem reaprender nada.**

---

## 6. Mapa rápido (cola de condução)

| Movimento | Projeto | Comando-chave | O que a plateia vê |
|---|---|---|---|
| **APRENDER** | Conduit | `/bootstrap-brownfield` → `/build-reference-standard` | `reference/` (estrutura **+ objectives/**) nascendo de código real |
| ponte | — | `cp -r ../realworld/reference .` | a mesma régua entrando noutro repo |
| **VERIFICAR** | Gilded Rose | `/objective-to-sdd` (maintainability) | `MNT-02` deep nesting apontado em `update_quality` → spec |
| **TRAVAR** | Gilded Rose | implementar GR-42 → tocar `item.py` | **scope_guard exit 2** (clímax) |
| verde | Gilded Rose | `python -m unittest …` | **11 testes OK**, área protegida intacta |
| reutiliza | — | `/objective-to-sdd` noutro repo igual | o próximo projeto herda `reference/` e passa pelo mesmo checklist |
</content>

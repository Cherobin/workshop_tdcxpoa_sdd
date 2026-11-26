# Protected Areas — Gilded Rose

Gerado por `detect-protected-areas` (mode: `recall`) · commit `f43f399` · 2026-11-26
compliance_profile: generic. Favorece **recall** (flag liberal; baixa confiança é revisável).

## PA-1 — Classe `Item` (contrato de outra equipe) 🛑

| Campo | Valor |
|---|---|
| **Path** | `python/item.py` (classe `Item`) |
| **Categorias** | External Contract · Data Integrity |
| **Confiança** | **Alta** |
| **Sinais** | (1) comentário marcador `item.py:2` — *"AREA PROTEGIDA: pertence ao goblin... Nao altere (RESTRICTED)"*; (2) contrato de dados consumido por `gilded_rose.py` e pelos testes; (3) regra do constitution "classe Item é de outra equipe". |
| **Política** | **RESTRICTED → na prática FORBIDDEN**: proibido alterar, renomear, extrair ou deletar. Permitido: ler, importar, testar. Toda regra nova vai em `gilded_rose.py`. |
| **Enforcement** | Técnico: `scope_guard` (PreToolUse) bloqueia edição — `item.py` está fora de `arquivos_permitidos` da task ativa. Verificado: edição → exit 2. |

## PA-2 — Regras de envelhecimento (`update_quality`)

| Campo | Valor |
|---|---|
| **Path** | `python/gilded_rose.py` — `GildedRose.update_quality` (linhas 10–37) |
| **Categorias** | Business-Critical Logic |
| **Confiança** | Média |
| **Sinais** | (1) lógica central de precificação/qualidade do inventário; (2) dívida técnica (arrow code) → risco alto de regressão ao mexer; (3) alvo do ticket GR-42. |
| **Política** | **ALLOWED-WITH-REVIEW** para mudança **aditiva** (adicionar Conjured). **RESTRICTED** para refactor/reescrita (exige spec/plan + aprovação). FORBIDDEN alterar as invariantes (quality 0–50, Sulfuras fixo). |
| **Enforcement** | Documentário + `compile_check` (PostToolUse) roda os testes de caracterização a cada edição → regressão vira erro imediato. |

## PA-3 — Testes de caracterização (rede de segurança)

| Campo | Valor |
|---|---|
| **Path** | `python/tests/test_gilded_rose.py` |
| **Categorias** | Data Integrity |
| **Confiança** | Baixa (flag de recall) |
| **Sinais** | travam o comportamento legado; se forem afrouxados, a rede de segurança some. |
| **Política** | ALLOWED-WITH-REVIEW: pode **adicionar** testes (ex.: AC Conjured); **não** relaxar asserts existentes sem justificativa. |

## Resumo
- Áreas: **3** · Categorias cobertas: External Contract, Data Integrity, Business-Critical Logic.
- Flag de recall: 3/3 arquivos de produção — **100%** (projeto minúsculo; esperado, não é sobre-flag real).
- **1 área com enforcement técnico ativo** (PA-1 via scope_guard) — raro e é o destaque do lab.

Self-validation: PASSED · 2026-11-26.

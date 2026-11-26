# Pattern Catalog — Gilded Rose

Gerado por `analyze-codebase-patterns` · commit `f43f399` · 2026-11-26

> ⚠️ **AVISO DE BAIXO SINAL (skill rule `warn`):** o código-fonte tem **2 arquivos / ~50 linhas**
> (`gilded_rose.py`, `item.py`), bem **abaixo do limiar estatístico da skill (< 20 arquivos)**.
> Padrões não são estatisticamente significativos aqui — o valor deste projeto é o **fluxo** e as
> **áreas protegidas**, não a mineração de padrões. Catálogo abaixo é descritivo, não canônico.

## Inventário
| Pacote | Arquivos | Categoria dominante |
|---|---|---|
| `python/` | 2 | Business-Critical Logic (1) + Data model (1) |
| `python/tests/` | 1 (excluído por `test/**`) | — |

Uncategorized: 0%.

## Padrões / observações

### P1 — Modelo de dados anêmico imutável de contrato
- **Frequência:** 1/1 (a classe `Item`)
- **Exemplo canônico:** `item.py:5` — `Item(name, sell_in, quality)` só com estado + `__repr__`.
- **Confiança:** alta. É o contrato de dados; **não deve ser alterado** (ver protected-areas).

### A1 — ANTI-PATTERN: condicional profundamente aninhada ("arrow code")
- **Onde:** `gilded_rose.py:10–37` — `update_quality` com `if` aninhado até **5 níveis**.
- **Por quê é anti-pattern:** ilegível, difícil de estender sem quebrar; é exatamente a dívida que o
  ticket Conjured expõe.
- **Recomendação:** extrair estratégia por tipo de item (polimorfismo) — **mas** só com spec/plan
  (é Business-Critical Logic; ver protected-areas).

### A2 — ANTI-PATTERN: dispatch por *magic string*
- **Onde:** `gilded_rose.py:12,17,27,30` — tipos de item decididos por `item.name == "Aged Brie"` etc.
- **Impacto:** acoplamento frágil entre nome de exibição e regra de negócio.

## Categorias (6-taxonomia)
Architectural: 0 · Persistence: 0 · API contracts: 0 · Cross-cutting: 0 ·
**Security/audit/data-integrity: 1** (modelo Item — integridade de contrato) · Domain-specific: 1 (aging rules).

Self-validation: PASSED (low-signal flagged) · 2026-11-26.

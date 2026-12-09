# Glossary — Gilded Rose

Gerado por `extract-domain-terms` · commit `f43f399` · 2026-11-26
Fonte: `python/gilded_rose.py`, `python/item.py`. Termos canônicos extraídos do código e do ticket.

| Termo canônico | Definição | Aliases / evitar | Fonte |
|---|---|---|---|
| **Item** | Produto vendável com `name`, `sell_in`, `quality`. Modelo de dados imutável de contrato. | "produto", "mercadoria" | `item.py:5` |
| **Quality** (`quality`) | Quão valioso é o item (int). Faixa 0–50; **nunca negativa**. | "valor", "qualidade" | `item.py:8` |
| **SellIn** (`sell_in`) | Dias restantes para vender o item. Pode ficar negativo (vencido). | "prazo", "validade" | `item.py:7` |
| **update_quality** | Operação diária que envelhece **todos** os itens aplicando as regras por tipo. | "tick", "atualizar" | `gilded_rose.py:10` |
| **Degrade** | Redução da `quality`. Normal: −1/dia; **após a validade (`sell_in < 0`): −2/dia**. | "piorar" | `gilded_rose.py:13` |
| **Aged Brie** | Item especial que **melhora** (quality sobe) com o tempo, até 50. | — | `gilded_rose.py:10` |
| **Sulfuras** | Item lendário: **nunca muda** (`quality` fixo em 80, `sell_in` não decrementa). | "Sulfuras, Hand of Ragnaros" | `gilded_rose.py:12` |
| **Backstage passes** | Sobe de qualidade conforme o show se aproxima (+2 com `sell_in<11`, +3 com `<6`) e **zera** após o show. | "ingresso" | `gilded_rose.py:17` |
| **Conjured** | *(novo, ticket GR-42)* item que degrada no **dobro** da velocidade normal. | "conjurado" | `tasks/T-conjured.yaml` |

**Cobertura dos termos-núcleo do constitution (domain_hint retail-inventory):** item ✓, quality ✓,
sell_in ✓, aging rules ✓ — **PASSED** (0 termos-núcleo ausentes).

**Flagged:** nenhum. Os nomes de tipo de item são **magic strings** no código (`"Aged Brie"`, etc.) —
ver anti-pattern no pattern-catalog.

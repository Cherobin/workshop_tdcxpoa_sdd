# Constitution — Gilded Rose

Gerado por `/bootstrap-constitution` (mínimo, para o lab). Commit: `f43f399`.

## Domínio
Sistema de inventário de uma loja ("Gilded Rose"): itens com **qualidade** e **prazo de venda**
que mudam a cada dia conforme regras por tipo de item.

- **domain_hint:** retail-inventory (item, quality, sell_in, aging rules)
- **compliance_profile:** generic (lab; sem regulação real)

## Princípios
1. **Comportamento legado é sagrado até a spec dizer o contrário** — caracterize antes de mudar.
2. **A classe `Item` é de outra equipe** ("o goblin") — não pode ser alterada.
3. **Spec antes de código** — toda regra nova (ex.: Conjured) vem de um ticket + critérios de aceite.
4. **Testes são a rede de segurança** — nenhuma mudança sem teste verde.

## Não-negociáveis
- Não alterar `item.py` (classe `Item`).
- Não quebrar os testes de caracterização existentes.
- Qualidade nunca negativa; nunca acima de 50 (exceto Sulfuras = 80, fixo).

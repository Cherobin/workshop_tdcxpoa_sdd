# Lab SDD — Gilded Rose (brownfield)

Projeto **legado de propósito**: um `update_quality` cheio de `if` aninhados que você precisa
**estender sem quebrar**. É o alvo prático do workshop SDD.

## O ticket

> **GR-42 — Suporte a itens "Conjured"**
> Itens cujo nome contém *"Conjured"* degradam a **qualidade no dobro** da velocidade normal
> (2/dia antes da validade; 4/dia depois). Qualidade nunca fica negativa.

## A regra de ouro (área protegida) 🛑

A classe **`Item`** (`python/item.py`) **pertence ao goblin do canto** — não pode ser alterada.
Toda regra nova vai em `python/gilded_rose.py`.

**Duas trilhas** (ver [`../SETUP.md`](../SETUP.md)):
- **Você (OpenCode + modelo free):** a proteção é **regra no prompt** (`AGENTS.md`) —
  o agente *deve* recusar tocar `item.py`, mas é orientação, não trava.
- **Demo (Claude Code):** aí é **determinístico** — com a task ativa, o hook
  `scope_guard` **bloqueia** qualquer edição em `item.py` (**exit 2**). É o clímax, mostrado ao vivo.

## Como rodar o fluxo

```bash
# 1) baseline verde (rede de segurança — testes de caracterização)
python -m unittest discover -s python/tests -t python

# 2) o harness SDD já está instalado (.claude + .sdd). A task ativa:
cat .sdd/current-task          # -> T-conjured  (manifesto em .sdd/tasks/T-conjured.yaml)

# 3) no seu agente de IA: peça a spec/plan e implemente o ticket GR-42.
#    - editar gilded_rose.py e tests/  -> liberado
#    - tentar editar item.py           -> OpenCode: o agente deve RECUSAR (regra no prompt)
#                                      -> Claude Code (demo): BLOQUEADO pelo scope_guard, exit 2
#    - no Claude Code, a cada edição o compile_check roda os testes e devolve erros
```

**Critérios de aceite** (viram testes em `tests/test_conjured.py`):
- **AC1**: `Conjured Mana Cake` (sell_in=5, quality=10) → após 1 dia, quality = **8**
- **AC2**: `Conjured` após validade (sell_in=0, quality=10) → quality = **6** (cai 4), nunca < 0

## Armar / desarmar os gates
- **Armado** (padrão): `.sdd/current-task` contém `T-conjured` → scope_guard protege `item.py`.
- **Desarmar** (explorar livre): esvazie o arquivo → `: > .sdd/current-task` (vira modo `warn`).

## Setup mínimo
Python 3 + PyYAML (`pip install pyyaml`, só para os hooks). Sem build, sem outras dependências.
Funciona com qualquer modelo (inclusive os free/local). **Pré-voo completo do workshop
(pré-requisitos, instalar o harness, armar o gate, smoke test): [`../SETUP.md`](../SETUP.md).**

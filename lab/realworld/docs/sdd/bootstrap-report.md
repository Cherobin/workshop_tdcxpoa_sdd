# SDD Brownfield Bootstrap Report — Conduit (Django RealWorld)

Generated: 2026-11-26T00:00:00Z
Codebase commit: `29c9d42`
Workflow: bootstrap-brownfield (auto mode)
Constitution version: 2026-11-26

## Artifacts produced

| Artifact | Path | Status | Counts |
|---|---|---|---|
| Pattern catalog | docs/sdd/pattern-catalog.md | PASSED | 5 padrões + 2 anti-patterns / 6 cats / 0 inconsistências |
| Glossary | docs/sdd/glossary.md | PASSED | 11 termos / 1 domínio / 1 flagged |
| Protected areas | docs/sdd/protected-areas.md | PASSED | 3 áreas / 4 cats / 1 low-conf |

## Summary findings

Conduit é um backend Django/DRF de **34 arquivos** com **arquitetura em camadas repetida** em 4 apps —
sinal forte para mineração de padrões (contraste com o kata Gilded Rose). O bootstrap canonizou 5 padrões
(base model abstrato, renderer por recurso, serializers DRF, signals, auth JWT) e surfou **2 achados reais**:
um **bug latente** no renderer de paginação e um **achado de segurança** (`jwt.decode` sem `algorithms`).

O destaque de compliance é a área **PA-1 (Autenticação & JWT)**: alta confiança, política FORBIDDEN,
com um ticket de segurança já identificado — exatamente o valor que justifica rodar o SDD antes de deixar
um agente mexer no código.

## Critical warnings

1. **[security] `jwt.decode` sem `algorithms=`** (`authentication/backends.py:78`) — classe de CVE do PyJWT. Abrir ticket.
2. **[bug] Renderer de paginação quebrado** (`core/renderers.py:16` usa atributo inexistente) — `AttributeError` em respostas paginadas.

## Cross-validation results

### Glossary ↔ pattern catalog
Nenhuma inconsistência. Padrões usam termos canônicos (User, Article, Profile, Tag, TimestampedModel, renderer).

### Glossary ↔ protected areas
Nenhuma inconsistência. PA-1/2/3 referenciam termos canônicos (User, JWT token, TimestampedModel, renderer).

### Pattern catalog ↔ protected areas
Nenhuma inconsistência. P5 (auth JWT, security) → **PA-1**; P1 (TimestampedModel) → **PA-2**; P2 (renderer) → **PA-3**; anti-pattern A1 (bug paginação) → referenciado em PA-3. Mapeamento completo.

**Total de inconsistências: 0.**

## Coverage gaps
Nenhuma lacuna crítica. As 6 categorias de padrão têm cobertura; segurança bem representada.

## Recommended next steps

1. Abrir ticket **de segurança** para o `jwt.decode` (área FORBIDDEN — não corrigir ad-hoc).
2. Abrir ticket **de bug** para a paginação do renderer.
3. Usar o pattern-catalog como referência ao adicionar qualquer recurso novo (manter o esqueleto model→serializer→view→renderer).
4. (demo) Mostrar que, ao tentar mexer em `authentication/`, o agente deve parar no checkpoint de área protegida.

## Skill execution metadata

| Skill | Wall time | Files analyzed | Warnings emitted |
|---|---|---|---|
| analyze-codebase-patterns | ~6s | 34 | 0 |
| extract-domain-terms | ~4s | 34 | 1 (author = papel) |
| detect-protected-areas | ~5s | 34 | 2 (1 security, 1 bug) |

## Acceptance criteria

- [x] As três skills passaram self-validation
- [x] Cross-validation sem inconsistências (0)
- [x] Cobertura dos termos-núcleo do domínio PASSED
- [ ] Achados de segurança/bug viram tickets (decisão humana)
- [ ] Report revisado por tech lead + segurança

Status: **DRAFT** até os dois últimos itens.

# Pattern Catalog — Conduit (Django RealWorld)

Gerado por `analyze-codebase-patterns` · commit `29c9d42` · 2026-11-26
Codebase: `conduit/apps/` — 34 arquivos .py (fora de migrations). Domínio: blog social (Medium-like).

> ✅ **Sinal FORTE:** 4 apps (`authentication`, `profiles`, `articles`, `core`) com o **mesmo
> esqueleto repetido** (models + serializers + views + renderers + urls). Padrões estatisticamente
> significativos — contraste com o kata Gilded Rose (2 arquivos, baixo sinal).

## Inventário
| App | Arquivos-chave | Categoria dominante |
|---|---|---|
| core | models, renderers, exceptions, utils | Cross-cutting (base compartilhada) |
| authentication | models, backends, serializers, views, renderers, signals | Security |
| profiles | models, serializers, views, renderers | Persistence + API |
| articles | models, relations, serializers, views, renderers, signals | Persistence + API + Domain |

Uncategorized: 0%.

## Padrões canônicos

### P1 — Base model abstrato `TimestampedModel` · **Persistence**
- **Frequência:** 4/4 modelos de domínio herdam dele.
- **Canônico:** `core/models.py:4` — `abstract=True`, `created_at`/`updated_at`, `ordering` padrão.
- **Contraste:** `articles/models.py` (Article, Comment, Tag), `authentication/models.py` (User).
- **Confiança:** alta. É a convenção de persistência do projeto.

### P2 — Renderer JSON por recurso (Template Method) · **API contracts**
- **Frequência:** 5 renderers / 4 apps — **100%** dos apps com saída.
- **Canônico:** `core/renderers.py:6` — `ConduitJSONRenderer` (base) com `object_label` + `render()` que embrulha a resposta.
- **Especializações:** `ArticleJSONRenderer`/`CommentJSONRenderer` (`articles/renderers.py:4,10`), `UserJSONRenderer` (`authentication/renderers.py:4`), `ProfileJSONRenderer` (`profiles/renderers.py:4`).
- **Confiança:** alta. Padrão arquitetural mais forte do repo.

### P3 — DRF `ModelSerializer` por recurso · **API contracts**
- **Frequência:** 3/3 apps de domínio (`articles`, `authentication`, `profiles`).
- **Canônico:** `articles/serializers.py`, `authentication/serializers.py`, `profiles/serializers.py`.
- **Confiança:** alta.

### P4 — Efeitos colaterais via Signals · **Cross-cutting**
- **Frequência:** 2 apps.
- **Canônico:** `@receiver(post_save, sender=User)` → cria Profile (`authentication/signals.py:8`); `@receiver(pre_save, sender=Article)` → slugify (`articles/signals.py:9`).
- **Confiança:** média. Convenção consistente mas implícita (acoplamento invisível no fluxo).

### P5 — Autenticação JWT via backend custom · **Security/audit/data-integrity (98% threshold)**
- **Canônico:** `authentication/backends.py` — `JWTAuthentication` (header `Token <jwt>`), `authentication/models.py` (User + geração de token).
- **Confiança:** alta. → mapeia para **área protegida** (ver protected-areas.md).

## Anti-patterns / achados

### A1 — 🐛 Bug latente no renderer base
- **Onde:** `core/renderers.py:16` usa `self.pagination_count_label`, mas o atributo definido é `pagination_object_count` (`:10`). Qualquer resposta **paginada** → `AttributeError`.
- **Severidade:** alta (quebra em runtime no caminho de paginação). Candidato a ticket.

### A2 — Lógica de negócio em serializers/views
- Regras (ex.: favorite/follow) espalhadas entre serializers e views — candidato a *service layer*. Documentário; refatorar só com spec.

## Categorias (6-taxonomia)
Architectural: 1 (P2) · Persistence: 1 (P1) · API contracts: 2 (P2,P3) · Cross-cutting: 1 (P4) ·
**Security/audit/data-integrity: 1 (P5)** · Domain-specific: 1 (slug/tag/favorite).

Self-validation: PASSED · 2026-11-26.

# Glossary — Conduit (Django RealWorld)

Gerado por `extract-domain-terms` · commit `29c9d42` · 2026-11-26

| Termo canônico | Definição | Fonte |
|---|---|---|
| **User** | Conta autenticável; login por **email** (`USERNAME_FIELD='email'`); emite JWT. | `authentication/models.py:56,85` |
| **Profile** | Perfil público 1-para-1 com User: `bio`, `image`, segue outros e favorita artigos. | `profiles/models.py:6` |
| **Article** | Publicação com `slug` (único), `title`, `body`, `author`, `tags`. | `articles/models.py:6` |
| **Comment** | Comentário de um User (author) em um Article. | `articles/models.py:30` |
| **Tag** | Rótulo de artigo (`tag`, `slug`). Relação N-para-N com Article. | `articles/models.py:42` |
| **Slug** | Identificador URL-safe derivado do título/tag (gerado por signal `pre_save`). | `articles/models.py:7`, `articles/signals.py:9` |
| **Author** | O `User`/`Profile` dono de um Article ou Comment (FK `author`). | `articles/models.py:18,37` |
| **Follow / Unfollow** | Profile segue/deixa de seguir outro (`follows` N-para-N). | `profiles/models.py:29,44,48` |
| **Favorite** | Profile marca um Article como favorito (`favorites` N-para-N). | `profiles/models.py:35,60` |
| **JWT token** | Credencial assinada (HS256) devolvida no login; header `Token <jwt>`. | `authentication/models.py:127` |
| **TimestampedModel** | Base abstrata com `created_at`/`updated_at`; herdada por todos os modelos. | `core/models.py:4` |

**Cobertura dos termos-núcleo (domain_hint social-blogging):** user ✓, profile ✓, article ✓,
comment ✓, tag ✓, follow ✓, favorite ✓ — **PASSED** (0 ausentes).

**Flagged:** "author" é um papel (role) do User, não uma entidade separada — documentar para evitar
que agentes criem um modelo `Author` redundante.

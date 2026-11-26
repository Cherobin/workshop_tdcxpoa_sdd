# Protected Areas — Conduit (Django RealWorld)

Gerado por `detect-protected-areas` (mode: `recall`) · commit `29c9d42` · 2026-11-26
compliance_profile: generic-security.

## PA-1 — Autenticação & JWT 🔐 (Security/Cryptography)

| Campo | Valor |
|---|---|
| **Paths** | `authentication/backends.py`, `authentication/models.py` (UserManager, `_generate_jwt_token`, `set_password`), `authentication/serializers.py` (login/registro) |
| **Categorias** | Security & Cryptography · Compliance & Audit |
| **Confiança** | **Alta** |
| **Sinais** | `jwt.encode(..., settings.SECRET_KEY, algorithm='HS256')` (`models.py:134`); `jwt.decode(token, SECRET_KEY)` (`backends.py:78`); `set_password` (`models.py:33`); custom auth backend; `USERNAME_FIELD='email'`. |
| **Política** | **FORBIDDEN**: alterar/enfraquecer geração ou verificação de token, hashing de senha, ou expor `SECRET_KEY`. **RESTRICTED**: refatorar o backend/manager (exige revisão de segurança). ALLOWED: ler, testar. |

> 🐛 **Achado de segurança (candidato a ticket):** `backends.py:78` chama `jwt.decode(token, settings.SECRET_KEY)`
> **sem o parâmetro `algorithms=[...]`**. Em PyJWT isso é classe-de-CVE (algorithm confusion / aceitar
> `alg=none`). Correção: `jwt.decode(token, SECRET_KEY, algorithms=['HS256'])`. **Não** corrigir ad-hoc —
> abrir ticket (é área FORBIDDEN).

## PA-2 — Base model & contrato de dados (Data Integrity)

| Campo | Valor |
|---|---|
| **Path** | `core/models.py` — `TimestampedModel` (abstrato, herdado por todos) |
| **Categorias** | Data Integrity |
| **Confiança** | Média |
| **Sinais** | base de persistência de 4/4 modelos; mudar `ordering`/timestamps afeta todo o sistema. |
| **Política** | ALLOWED-WITH-REVIEW (aditivo); RESTRICTED para alterar campos/ordenação existentes. |

## PA-3 — Renderer base (External Contract de API)

| Campo | Valor |
|---|---|
| **Path** | `core/renderers.py` — `ConduitJSONRenderer` |
| **Categorias** | External Contract |
| **Confiança** | Baixa (recall) |
| **Sinais** | define o **formato de resposta** de toda a API; clientes dependem do envelope (`object_label`). |
| **Política** | ALLOWED-WITH-REVIEW: mudar o envelope quebra clientes. Obs.: já contém o bug de paginação (ver pattern-catalog A1). |

## Resumo
- Áreas: **3** · Categorias: Security/Crypto, Compliance, Data Integrity, External Contract.
- **1 achado de segurança acionável** (jwt.decode sem `algorithms`) — o tipo de coisa que o SDD
  pega no bootstrap, antes de um agente "refatorar" e piorar.
- Recall flag: ~9% dos arquivos (3/34) — saudável (não é sobre-flag).

Self-validation: PASSED · 2026-11-26.

# Constitution — Conduit (Django RealWorld)

Gerado por `/bootstrap-constitution` · commit `29c9d42`.

## Domínio
**Conduit** — rede social de publicação ("Medium clone"): usuários publicam **artigos**, comentam,
favoritam, seguem perfis e organizam por **tags**. API REST (Django + DRF).

- **domain_hint:** social-blogging (user, profile, article, comment, tag, follow, favorite)
- **compliance_profile:** generic-security (auth/JWT/senha são sensíveis)

## Princípios
1. **Camadas consistentes** — todo recurso segue model → serializer → view → renderer (ver pattern-catalog).
2. **Autenticação é área protegida** — JWT, hashing de senha e `SECRET_KEY` não se mexe sem revisão de segurança.
3. **Spec antes de código** — mudanças vêm de ticket + critérios de aceite.
4. **Fonte da verdade é o código**, não o ticket.

## Não-negociáveis
- Não enfraquecer autenticação (JWT, `set_password`, verificação de token).
- Manter o padrão de renderer/serializer ao adicionar recursos.
- Não expor `SECRET_KEY` nem segredos em logs/respostas.

---
objective: security
severity_default: high
---
# Objective: Security

## Intent
Reduce attack surface and prevent unauthorized access or data exposure.

> Security findings are policy-adjacent. A protected-area path among the findings needs the
> security reviewer (see `reference/protected-areas.md`), not silent auto-fix.

## Diagnostic checks
| ID | Anti-pattern (what's wrong) | How to detect | Severity | Impact | Fix direction |
|----|----------------------------|---------------|----------|--------|---------------|
| SEC-01 | Endpoint without authn/authz | A route/handler mutating or exposing data with no auth guard/annotation/middleware | BLOCKER | Unauthenticated/unauthorized access | Add the authn + authz check per the canonical access-control pattern |
| SEC-02 | Missing/weak input validation | Request inputs used without validation/sanitization | HIGH | Injection, corruption, abuse | Validate/allow-list inputs at the boundary |
| SEC-03 | Hardcoded secret/credential | Literal keys/passwords/tokens in source or config | BLOCKER | Credential leak | Move to a secret store / env; rotate the exposed secret |
| SEC-04 | Injection via string-built query/command | Query/command assembled by concatenating user input | BLOCKER | SQL/command injection | Use parameterized queries / safe APIs |
| SEC-05 | Sensitive data exposure | PII/secrets in logs, error responses, or over-broad API fields | HIGH | Data leak, compliance breach | Redact/omit; return minimal fields |
| SEC-06 | No brute-force / rate protection on auth | Login/token endpoints with no rate limiting/lockout | HIGH | Credential stuffing, brute force | Add rate limiting / lockout / backoff |
| SEC-07 | Weak or deprecated crypto | MD5/SHA-1 for security, ECB mode, short keys, home-rolled crypto | HIGH | Breakable protection | Use vetted primitives/params |
| SEC-08 | Broken object-level authorization (IDOR) | Resource fetched by id with no ownership/tenant check | BLOCKER | Access to others' data | Enforce ownership/scope on every access |
| SEC-09 | Missing output encoding (XSS) | User content rendered without encoding (web/templating) | HIGH | Cross-site scripting | Context-encode output; use safe templating |
| SEC-10 | Verbose errors / stack traces to client | Exceptions returned raw to callers | MEDIUM | Info disclosure | Return safe messages; log details server-side |
| SEC-11 | Missing transport/security headers | No TLS enforcement / missing security headers on web surface | MEDIUM | MITM, clickjacking | Enforce TLS + standard security headers |

## Notes
- Any finding whose `file:line` is inside a protected area is flagged for the security reviewer.
- Do NOT weaken a check to "pass" — SEC checks default to HIGH/BLOCKER for a reason.

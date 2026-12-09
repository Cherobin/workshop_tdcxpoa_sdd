---
objective: observability
severity_default: medium
---
# Objective: Observability

## Intent
Make the system's behavior visible: you can tell what happened, where, and why, from logs,
metrics, and traces — without adding a debugger.

## Diagnostic checks
| ID | Anti-pattern (what's wrong) | How to detect | Severity | Impact | Fix direction |
|----|----------------------------|---------------|----------|--------|---------------|
| OBS-01 | Unstructured logging | `print`/`console`/ad-hoc stdout instead of a structured logger | MEDIUM | Unsearchable logs; no fields | Use the structured logger with key/value fields |
| OBS-02 | No correlation/request id | Requests not tagged with a correlation/trace id propagated across calls | MEDIUM | Can't stitch a request across components | Generate + propagate a correlation id |
| OBS-03 | No metrics on key operations | Critical paths emit no latency/error/throughput metrics | MEDIUM | Blind to regressions and load | Instrument counters/timers on key ops |
| OBS-04 | Errors swallowed without logging | Catch blocks that neither log nor rethrow | HIGH | Silent failures | Log with context (and rethrow/handle) |
| OBS-05 | No tracing on cross-service calls | Remote calls without span/trace propagation | MEDIUM | Can't locate latency across services | Add distributed tracing / propagate context |
| OBS-06 | Logging sensitive data | PII/secrets/tokens written to logs | HIGH | Data leak (ties to SEC-05) | Redact/omit sensitive fields |
| OBS-07 | No health/readiness signal | Deployable service with no liveness/readiness endpoint | MEDIUM | Bad instances keep serving (ties REL-06) | Add health/readiness probes |
| OBS-08 | Log-level misuse | Everything at one level; errors at INFO or noise at ERROR | LOW | Noise drowns signal | Use levels meaningfully |
| OBS-09 | No SLO/alerting signals | No metric that an alert could fire on for the key user journeys | LOW | Failures found by users, not alerts | Emit SLI metrics for the key journeys |
| OBS-10 | High-cardinality metric labels | Labels like user-id/request-id on metrics | LOW | Metrics cost/cardinality blowup | Move high-cardinality data to logs/traces |

## Notes
- OBS-06 overlaps with security (SEC-05) — `/objective-to-sdd` de-dups shared findings.
- Health checks (OBS-07) overlap with reliability (REL-06); report once.

---
objective: reliability
severity_default: high
---
# Objective: Reliability / Resilience

## Intent
Keep the system correct and available when dependencies fail, retry, or run concurrently.

## Diagnostic checks
| ID | Anti-pattern (what's wrong) | How to detect | Severity | Impact | Fix direction |
|----|----------------------------|---------------|----------|--------|---------------|
| REL-01 | Remote call without timeout | HTTP/RPC/DB client with no timeout configured | HIGH | One hung dependency exhausts threads | Set connect/read timeouts everywhere |
| REL-02 | No retry/backoff on transient failure | Network/IO call with no retry, or retry with no backoff/jitter | MEDIUM | Flakiness; retry storms | Add bounded retry with exponential backoff + jitter |
| REL-03 | No circuit breaker on unstable dependency | Repeated calls to a failing dependency with no breaker/bulkhead | MEDIUM | Cascading failure | Add a circuit breaker / bulkhead |
| REL-04 | Non-idempotent write exposed to retries | POST/handler that duplicates effects if retried; no idempotency key | HIGH | Double charges/records on retry | Make idempotent (idempotency key / upsert) |
| REL-05 | Swallowed exceptions | Broad catch that logs nothing or continues silently | HIGH | Failures hidden; corrupt state | Handle explicitly; fail fast or compensate |
| REL-06 | Missing health/readiness checks | No liveness/readiness endpoint for a deployable service | MEDIUM | Bad instances keep serving traffic | Add health/readiness probes |
| REL-07 | No graceful degradation | A non-critical dependency failure takes down the main path | MEDIUM | Full outage from a partial failure | Add fallback / degrade gracefully |
| REL-08 | Unsynchronized shared mutable state | Shared mutable field/singleton mutated without concurrency control | HIGH | Race conditions, corruption | Make immutable, or guard with proper synchronization |
| REL-09 | Unbounded queue/buffer | Producer/consumer buffer with no size bound | MEDIUM | Memory exhaustion under load | Bound the queue; apply backpressure |
| REL-10 | No timeout/cancellation on long work | Long-running task with no cancellation/deadline | LOW | Stuck work holds resources | Add deadlines/cancellation |

## Notes
- REL-04 applies to operations with side effects; pure reads are exempt.
- Distinguish transient (retryable) from permanent errors before recommending REL-02.

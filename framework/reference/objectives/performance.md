---
objective: performance
severity_default: medium
---
# Objective: Performance

## Intent
Reduce latency and resource use per request; keep behavior bounded as data grows.

## Diagnostic checks
| ID | Anti-pattern (what's wrong) | How to detect | Severity | Impact | Fix direction |
|----|----------------------------|---------------|----------|--------|---------------|
| PERF-01 | List endpoint without pagination | Handler/controller returns a full collection (`findAll`, `SELECT` with no `LIMIT`); no page/size/limit/offset/cursor param | HIGH | Loads the whole table; response time and memory grow unbounded with data | Add pagination (page/size or cursor) following the canonical list pattern |
| PERF-02 | N+1 query | A loop issues one query per element; a lazy relation is accessed inside a loop | HIGH | O(n) DB round-trips instead of 1–2 | Batch-fetch / join / use a dataloader or `IN (...)` |
| PERF-03 | Missing index on hot filter/sort | Frequent query filters/sorts on a column with no matching index (check migrations/schema) | HIGH | Full scans under load | Add an index for the query's filter/sort columns |
| PERF-04 | No cache on hot, expensive read | Same expensive read (aggregation, remote call, heavy compute) repeated per request with stable inputs | MEDIUM | Repeated work; wasted latency | Cache the read (in-memory/distributed) with a sane TTL/invalidation |
| PERF-05 | Over-fetching | Selecting whole entities / `SELECT *` when few fields are used; no projection/DTO | MEDIUM | Larger payloads, more I/O, more serialization | Project only needed columns/fields |
| PERF-06 | Synchronous remote call in a loop | HTTP/RPC/DB call inside a per-item loop | HIGH | Chatty I/O; latency multiplies by n | Batch the call, or parallelize with bounded concurrency |
| PERF-07 | Missing timeouts / pool limits | Remote clients or DB pools with no timeout / unbounded pool | MEDIUM | One slow dependency stalls threads; cascading latency | Set connect/read timeouts and pool bounds |
| PERF-08 | Large payload without streaming/compression | Endpoints returning large bodies with no pagination, streaming, or compression | MEDIUM | High memory + transfer time | Stream/compress, or paginate |
| PERF-09 | Loading full dataset into memory | Reading an entire table/file into a list before processing | HIGH | Memory spikes; OOM risk at scale | Stream/iterate in bounded batches |
| PERF-10 | Repeated work not memoized | Pure/expensive computation recomputed within the same request | LOW | Wasted CPU | Memoize within request scope |

## Notes
- PERF-01 does not apply to endpoints that return a single record or a naturally-bounded set.
- Cache checks (PERF-04) do not apply to writes or reads that must be strongly consistent.
- Confirm indexes against the actual query plan when available, not just column names.

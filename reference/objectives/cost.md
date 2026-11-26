---
objective: cost
severity_default: medium
---
# Objective: Cost / Scale efficiency

## Intent
Reduce compute, I/O, and third-party spend per unit of work; avoid unbounded growth.

> Cost and performance overlap (e.g., pagination, caching help both). `/objective-to-sdd`
> de-duplicates shared findings across packs.

## Diagnostic checks
| ID | Anti-pattern (what's wrong) | How to detect | Severity | Impact | Fix direction |
|----|----------------------------|---------------|----------|--------|---------------|
| COST-01 | Expensive query repeated | Same costly query/aggregation run per request with stable inputs | HIGH | Wasted DB/compute spend | Cache or precompute; batch |
| COST-02 | Redundant external API calls | Same paid/3rd-party call issued multiple times per operation | HIGH | Direct per-call cost + latency | Memoize/dedupe within scope; batch |
| COST-03 | Unbounded resource growth | Logs/caches/tables/files that grow with no retention/eviction | MEDIUM | Storage cost creep; eventual failure | Add retention/eviction/TTL |
| COST-04 | Chatty inter-service communication | Many fine-grained calls where one coarse call would do | MEDIUM | Network + compute overhead | Coarsen the contract; batch/aggregate |
| COST-05 | Polling where events would do | Periodic polling of a resource that could push events/webhooks | MEDIUM | Constant idle spend | Switch to events/webhooks |
| COST-06 | Always-on work that could be lazy/scheduled | Eager/continuous work with infrequent need | LOW | Idle compute cost | Make lazy or schedule off-peak |
| COST-07 | Full scan driving compute | Missing pagination/index forcing scans on large data | HIGH | Compute scales with data size | Paginate + index (see PERF-01/03) |
| COST-08 | Oversized payloads / no compression | Large responses/messages moved uncompressed at volume | LOW | Egress + transfer cost | Compress; trim fields |

## Notes
- Cost findings are usually MEDIUM unless they scale with traffic/data (then HIGH).
- Prefer measurable evidence (call counts, row counts) over guesses when available.

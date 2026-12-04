---
name: app-performance
license: MIT
description: Speed up a slow web or mobile app with a measure-first pass — record a baseline, find the real bottleneck, apply the smallest targeted fix, then re-measure. Use when an app feels slow, loses users to latency, or needs a performance hardening pass before launch.
---

# App performance pass

Slow apps rarely have thirty problems. They usually have one or two real
bottlenecks and a long tail of noise. Work in a loop: measure, locate,
fix one thing, measure again. Never optimise on a guess.

## 1. Baseline before touching anything

- Capture numbers you can repeat later: for web, Lighthouse performance
  score and Largest Contentful Paint on the same machine and network;
  for APIs, p50/p95 latency and the slowest endpoints; for databases,
  the slowest queries.
- Write the numbers down with the conditions (device, network, dataset
  size). A fix you cannot compare against a baseline is an opinion.
- Set a target before starting (for example LCP under 2.5s, p95 under
  300ms) so "faster" has a finish line.

## 2. Find the bottleneck, classify it

Profile first; classify the dominant cost before choosing a fix:

- **Perceived speed** — the app works but feels dead while loading.
- **Frontend** — heavy pages, janky lists, wasteful re-renders.
- **Network / API** — too many, too big, or too serial requests.
- **Backend** — slow work done inline, wrong region, no pooling.
- **Database** — missing indexes, N+1 queries, over-fetching columns.

Fix the class that owns the baseline numbers. Skip checklist items that
do not fit the stack, and say why they were skipped.

## 3. Targeted fixes by class

Perceived speed:
- Skeleton screens instead of blank pages while content loads.
- Stream long AI or generated responses token by token.
- Optimistic UI for instant-feeling actions, with rollback on error.

Frontend:
- Serve images in WebP/AVIF, lazy-load below-the-fold images.
- Code-split per route; defer third-party scripts until after load.
- Virtualize long lists; stop unnecessary re-renders.
- Self-host fonts with few weights; cache static assets in the browser.
- Remove dependencies the app no longer uses.

Network / API:
- Dedupe duplicate calls; debounce search and filter inputs.
- Paginate lists instead of returning everything.
- Run independent requests in parallel; put timeouts on external APIs
  so one stuck dependency cannot take the app down.
- Compress responses (Brotli/Gzip); serve static assets via CDN.

Backend:
- Move slow work to background queues instead of the request path.
- Prefer SSR or static rendering where the page allows it.
- Keep the server in the same region as its database.
- Pool database connections; add a load balancer only when traffic
  actually demands it.

Database:
- Index the columns behind the most common queries.
- Select only the columns the screen needs.
- Hunt N+1 query patterns and batch them.

Caching (use deliberately, invalidation is the hard part):
- Cache hot, rarely-changing data (Redis, CDN, or browser cache) with
  an explicit invalidation or TTL story for every entry.

## 4. Validate like a user, not like a benchmark

- Re-run the exact baseline measurements under the same conditions and
  report before/after numbers, not adjectives.
- Test on a slow phone and a throttled network; fast office Wi-Fi
  hides the problems real users hit.
- Add tracing (for example OpenTelemetry) and real-user speed
  monitoring so the next regression is caught by data, not complaints.
- Apply one fix at a time when the effect matters, so a regression has
  an obvious suspect and an easy revert.

## Guardrails

- No premature optimisation: a fix without a measured bottleneck is
  churn. The 2% rule applies — if a cost is under ~2% of the total,
  fixing it changes nothing users can feel.
- Never trade correctness or security for speed: optimistic updates
  roll back, caches respect permissions, timeouts fail safe.
- Report honestly: what changed, the measured delta, what was skipped
  and why, and what to watch next.

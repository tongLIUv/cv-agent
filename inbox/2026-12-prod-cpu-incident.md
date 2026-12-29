# Production CPU saturation traced to an integration client looping on the API
Period: 2026-11-30 → 2026-12-08
Domains: observability, infrastructure
Proposed role: led, implemented — infra diagnosis within the user's authority (role rule); the user ran the investigation in Datadog and chose to record it in a hand-made notebook and dashboard outside Terraform; analysis done with an AI agent

## Context
The production server (16 cores) hosts the production platforms and several pre-production platforms. Production nginx logs are not collected; Datadog receives the PHP-FPM access logs (duration, CPU per request) and APM traces.

## Events
- 2026-11-30: a first burst of the same kind, 08:30–10:00 UTC [recalled: memory note prod-cpu-incident]
- 2026-12-02: production CPU at 85–92 % user from 10:30 UTC, load up to 113, with a pause 12:30–13:00 UTC [recalled: memory note prod-cpu-incident]
- 2026-12-02: found in Datadog (PHP-FPM access logs and APM spans): about 2/3 of the CPU came from one pre-production platform: ~58 req/s from one HTTP client (user agent okhttp 4.12) on two API routes: a collection GET of agencies by ERP reference with pagination off (the same ~8 values fetched ~14k times each) and a PATCH of job sites (the same items patched up to 12 times in 3 hours) → a sync loop; the same client also syncs production normally and runs a normal nightly sync (~14k calls); side load: message workers ~1 core [recalled: memory note prod-cpu-incident]
- 2026-12-02: user impact measured: up to 244k req/h (~68 req/s, vs a usual peak ~15 req/s), CPU 89 %, load 50, legacy pages p50 1.35 s / p95 5.7 s, about 2× slower for production users [recalled: memory note load-test-baseline]
- 2026-12-02: the user chose to build an incident notebook and a "job-site sync API" dashboard by hand in Datadog, outside Terraform, to move into Terraform if kept [recalled: memory note prod-cpu-incident]
- 2026-12-03: the automated trio (agencies GET, job sites GET, job sites PATCH, equal counts, ~2,500/h each, 10:40–17:00 UTC, no lunch dip) measured at ~9 % of the afternoon load; mostly a December pattern (Sep–Nov counts unequal) [recalled: memory note load-test-baseline]
- 2026-12-08: November chosen as the load-test reference month to keep this sync noise out (see load-testing) [recalled: memory note load-test-baseline]

## Diagnosis and root cause
- An integration client stuck in a loop on a pre-production platform; because pre-production shares the production server, a pre-production sync test slowed real production users [recalled: memory note prod-cpu-incident]
- The client could not be traced to an owner: no client IP in the collected data (production nginx logs not shipped, spans without client IP) [recalled: memory note prod-cpu-incident]

## What was done
- Per-platform, per-route and per-user-agent CPU attribution from PHP-FPM logs and APM spans
- Incident notebook and a dedicated dashboard

## Results and numbers
- ~2/3 of production CPU attributed to one client on one pre-production platform [recalled: memory note prod-cpu-incident]
- Impact: ~68 req/s vs ~15 usual peak, page latency ×2 [recalled: memory note load-test-baseline]

## Tools and technologies
Datadog (log analytics on PHP-FPM access logs, APM spans, notebooks, dashboards), PHP-FPM, Symfony API

## Decisions by the user
- 2026-12-02: hand-made notebook and dashboard outside Terraform for the incident [recalled: memory note prod-cpu-incident]

## What the user refused or ruled out
- Nothing recorded

## Lessons / reusable patterns
- Attribute CPU by platform, route and user agent before blaming the platform
- Pre-production on the production server lets tests hurt production users; isolate them or limit them per client
- Collect the web server logs with the client IP, or an incident cannot be traced to its owner

## Evidence (private)
Datadog notebook and dashboard made by hand on 2026-12-02 (IDs in the memory note); no repository trace

## Open questions for the user
- Was the client's owner found and the loop fixed? Did it happen again after 2026-12-02?
- Did you report the incident to anyone (manager, developers), and is the hand-made dashboard kept?

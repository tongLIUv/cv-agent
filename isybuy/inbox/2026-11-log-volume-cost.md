# Log volume, daily quota and the observability bill
Period: 2026-11-17 → 2026-12-30
Domains: observability, cost
Proposed role: led, implemented — work done within the manager's instruction of 17/11 (see Context), after the user's own cost estimate; the user asked each cost question, chose deduplication over dropping logs, chose to wait during the vendor outage rather than change things by hand, and closed the cost topic; analyses and code done with an AI agent

## Context
The recette log index has a 100k logs/day quota. From late November the quota was hit every day, after which nothing from the server was indexed until the next reset, leaving the log monitors blind. In December the Datadog bill rose and the user needed to know whether the new server caused it.

Instruction from the manager (17/11): wire 100 % of the environments into Datadog first, then review the cost with the service delivery manager [verified: Teams 17/11 with manager].

## Events
- 2026-11-17: the user analysed Datadog consumption (browser tests ~$750/month), estimated that the new recette server adds about $15/month and asked the manager "C'est okay pour toi ?"; answer: wire everything first, review the cost later (see Context) [verified: Teams 17/11 with manager]
- 2026-11-17: the manager reported 31,700 lines in 15 minutes (≈3M/day) from the new server; the user explained it was a one-off historical backfill when the agent started at 13:10; steady rate ~27 lines/min (~40k/day) [verified: Teams 17/11 with manager] [recalled: transcript 2026-11-17]
- 2026-11-25..12-01: quota reached daily, triggered by the scheduled end-to-end test run in the evening (~100k lines in 25 min); breakdown: 50 % framework deprecation notices (~10 per PHP request on the PHP 7 instance), 28 % static-file access lines, 10 % front files, ~1 % useful rest [recalled: memory note datadog-recette-quota]
- 2026-12-01: options shown (drop deprecations at the agent, drop static-file lines, index exclusion filters, raise the quota); the user chose instead to deduplicate deprecations in the image's logging config [recalled: memory note datadog-recette-quota]
- 2026-12-07: deprecations written about once an hour per message (Monolog deduplication) [verified: 83c6ff6, PR #41]
- 2026-12-08: measured: deprecations 28.7k/night → 195; static-file lines now 75 % → index exclusion filter for successful static files [recalled: memory note datadog-recette-quota] [verified: 1d1d27d, 123ef0d, PR #46]
- 2026-12-07: the user asked why the bill showed indexed logs +$55 (~$150/month); analysis: a leftover Kubernetes namespace of a finished ticket was crash-looping (workers and DNS lookups, ~335k logs/day ≈ 10M/month ≈ $26/month at list price); the recette index was capped and not the cause [recalled: memory note datadog-log-bill-idt-20470]
- 2026-12-14: the exclusion filter merged on 12-08 had never been applied (no pipeline ran for that merge); the hosted Terraform service had been suspended since 2026-12-09 after a security incident on the vendor side; user decided to WAIT, no hand change [recalled: memory note datadog-recette-quota]
- 2026-12-14: the leftover namespace was stopped (by its owners) [recalled: memory note datadog-log-bill-idt-20470]
- 2026-12-15: manual apply pipeline added and run; filter live [verified: ecef916, PR #48] [recalled: memory note datadog-recette-quota]
- 2026-12-17: billed containers explained: ~60 → ~75 from 2026-11-17 (the new server's 15 steady containers, lasting, est. ~$15/month net) and ~86 from 11-30 to 12-14 (the leftover namespace, gone); user decided no cost reduction needed [recalled: memory note datadog-container-bill]
- 2026-12-30: a load-test run (~90k requests) used up the test environment's 100k/day log quota by 10:17 UTC; the agent checked that the test results did not depend on logs (load tool, host metrics, database recorder, query statistics); excluding the load tool's user agent from indexing was listed as a follow-up [recalled: nightly sweep, conversation of 2026-12-30]

## Diagnosis and root cause
- Quota exhaustion: one noisy test run per night + deprecation spam + static-file access lines [recalled: memory note datadog-recette-quota]
- Bill increase: a forgotten Kubernetes namespace in another team's cluster, not the recette server [recalled: memory note datadog-log-bill-idt-20470]
- Unapplied change: the merge commit started no pipeline; the next run skipped apply because its changeset did not touch the Datadog folder [recalled: memory note datadog-recette-quota]

## What was done
- Deduplication of repetitive notices at the source instead of dropping them
- Index exclusion filter for successful static files (still counted, not indexed)
- Billing analysis by usage metrics and namespaces, read-only, with a written explanation
- Manual apply pipeline as a safety net for missed applies

## Results and numbers
- Up-front estimate (17/11): new recette server ~+$15/month; browser tests ~$750/month [verified: Teams 17/11 with manager] — the December billed-container analysis gave the same ~$15/month
- Deprecation logs 28.7k/night → 195 (−99 %) [recalled: memory note datadog-recette-quota]
- 75 % of the remaining nightly volume matched the static-file filter [recalled: memory note datadog-recette-quota]
- Bill: leftover namespace ~10M logs/month (~$26/month list), new server ~+10 billed containers (~$15/month est.) [recalled: memory notes]
- Contract context: ~$1,768/month plan, 10 committed hosts [recalled: memory note datadog-decisions]
- December indexed logs projected ~31M vs 18.3M in November at the 2026-12-17 recheck: leftover namespace ~+5.7M, recette index at its cap ~+2.5M, the rest production bursts; infra and APM hosts both 9 → 10, at the commitment [recalled: memory note datadog-log-bill]

## Tools and technologies
Datadog (indexes, quotas, exclusion filters, usage metrics, billable summary), Monolog deduplication handler, Terraform, Bitbucket Pipelines, Kubernetes (diagnosis only)

## Decisions by the user
- 2026-11-17: estimated the new server's cost before wiring it and asked for approval [verified: Teams 17/11 with manager]
- 2026-12-01: deduplicate deprecations rather than drop or raise the quota [recalled: memory note datadog-recette-quota]
- 2026-12-14: wait for the Terraform service, no hand change [recalled: memory note datadog-recette-quota]
- 2026-12-14: switch from a local apply to a custom apply pipeline (PR) [recalled: transcript summary 2026-12-14]
- 2026-12-17: no cost reduction needed [recalled: memory note datadog-container-bill]

## What the user refused or ruled out
- Raising the quota or dropping deprecation logs blindly [recalled: memory note datadog-recette-quota]
- Changing Datadog by hand outside Terraform [recalled: memory note datadog-recette-quota]

## Lessons / reusable patterns
- Before reading a log silence as an outage, check quota events
- Fix noise at the source (deduplication) before filtering or paying more
- Explain a bill with usage metrics split by host/namespace before acting; the obvious suspect may be innocent
- GitOps needs a manual "apply now" path for merges whose pipeline did not run

## Evidence (private)
Commits 83c6ff6, 1d1d27d, 123ef0d, ecef916; PR #41, #46, #48; Jira IDT-20470 (the leftover namespace's ticket, another team)

## Open questions for the user
- Did you contact the owners of the leftover namespace, or did it stop on its own?
- Is the quota still reached at night after the filter (check after 2026-12-15)?
- Who schedules the evening test run?

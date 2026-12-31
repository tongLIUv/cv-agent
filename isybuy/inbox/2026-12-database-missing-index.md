# Database load traced to a missing index and an application that re-reads options on every call
Period: 2026-12-30 → 2026-12-30
Domains: databases, observability
Keywords: PostgreSQL 13, pg_stat_statements, EXPLAIN ANALYZE, indexing, sequential scan, query performance tuning, N+1 queries, Doctrine ORM, PHP, load testing, root cause analysis, performance optimisation, DevOps
Proposed role: led, implemented — the user ran the diagnostic queries, asked why the database was not traced or analysed, and created the indexes on the test copy; analysis done with an AI agent; the permanent fix belongs to the application code and is not yet made

## Context
During load testing of the new platform (see load-testing), the database server needed to be explained: which queries used its CPU. The test database was a copy of production on a dedicated server.

## Events
- 2026-12-30: query statistics of the test copy read with pg_stat_statements after the first load run [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: root cause found: a per-customer options table (~40k rows, 4.5 MB) had only its primary key, while all four queries filter on other columns; 1.58 million full scans read 63 billion rows, ~4 ms per call, about 60 % of the database CPU [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: second cause, read in the application code: each option read reloads all of the group's options (~170 rows) and nothing is kept within the request, so 6 options cost 12–18 full scans (checked on a local checkout from November, to be confirmed on the current branch) [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: two composite indexes created on the test copy only, each in under 60 ms; EXPLAIN ANALYZE: ~4 ms → 0.12 ms and ~4.3 ms → 0.05 ms (35–80× faster); query statistics reset so the next run is measured on its own [recalled: nightly sweep, conversation of 2026-12-30]

## Diagnosis and root cause
- Missing composite indexes on the filtered columns, multiplied by repeated reads in the application [recalled: nightly sweep]
- Production very likely has the same gap, since the copy was restored from its dump with the same indexes; not checked on production [recalled]

## What was done
- Query statistics analysis, code reading, indexes on the test copy, before/after measurement of the query plans

## Results and numbers
- ~60 % of database CPU in the first run came from these queries; 35–80× faster per query after indexing [recalled: nightly sweep]
- Effect on platform throughput not yet measured [recalled]

## Tools and technologies
PostgreSQL 13 (pg_stat_statements, EXPLAIN ANALYZE), Doctrine, PHP, k6

## Decisions by the user
- 2026-12-30: try the indexes on the test copy before the next load runs [recalled: nightly sweep, conversation of 2026-12-30]

## What the user refused or ruled out
- none recorded

## Lessons / reusable patterns
- Read pg_stat_statements by total time, not mean time: a 4 ms query called very often can dominate
- Test an index on a production copy and measure the plan before proposing it to developers

## Evidence (private)
Table `options_clients`; application class OptionClientProcess; no commit or ticket yet (a Jira defect was proposed)

## Open questions for the user
- Was a Jira defect filed, and did the developers add the indexes by migration? Is production's table the same?
- What did the next load runs show with the indexes?

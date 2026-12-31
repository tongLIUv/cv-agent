# Load and performance testing of the new platform: production baseline, APM tracing, k6 on a cloud runner and a dedicated test database server
Period: 2026-12-02 → 2026-12-30
Domains: observability, databases, ci-cd, infrastructure, cost
Proposed role: led, implemented — after the team chose to stay on the current infrastructure and asked for a performance proof first (02/12), the user set the goal and phases, decided APM tracing, chose the load generator's place, approved the load numbers and pass criteria, kept the scope on infrastructure, decided and installed a dedicated test database on a third machine, and opened the epic with all tasks assigned to themselves; analyses, scripts and code done with an AI agent

## Context
On 2026-12-02 the team decided to stay on the current infrastructure for now and to prove the performance and traffic capacity of the new Docker platform without real users first (see qa-regression-support). Production is one legacy server (16 CPU / 64 GB) hosting several platforms; the new Docker test server and the old test server are both 4 CPU / 8 GB. Datadog keeps logs about 15 days and metrics 15 months. The test databases sit on a shared PostgreSQL server that is reset every night and has no monitoring view.

## Events
- 2026-12-02: goal set: prove the load capacity of the new setup without real users; step 1 = real traffic profile, read-only from Datadog (production PHP-FPM access logs, no server access) [recalled: memory note load-test-baseline]
- 2026-12-02: one-week production baseline: ~11 req/s in working hours across all platforms, peak minute ~15 req/s on the two main production platforms; legacy pages p50 0.69 s / p95 2.9 s, API p50 0.44 s / p95 3.4 s; CPU 30–40 %, load 6–8 on 16 CPUs, iowait ~0, ~45 GB RAM free → CPU-bound PHP [recalled: memory note load-test-baseline]
- 2026-12-02: the same data showed a production CPU saturation the same day (see prod-cpu-incident) [recalled: memory note load-test-baseline]
- 2026-12-03: plan agreed with the user: phase 1 = the new architecture is at least as good as current production; phase 2 = resilience tests; server checks on all platforms, application performance on production only [recalled: memory note load-test-baseline]
- 2026-12-03: 3-month baseline (Sep–Nov) from APM metrics, at the user's request: 25.2M requests (5.7–5.9M/month), working hours 8.5 req/s average / 12.2 p95, errors 0.11 %, legacy p50/p95/p99 0.58/2.66/7.2 s, API 0.37/3.25/10.7 s, CPU user 32 % avg / 50 % p95, PHP-FPM active workers p95 101 and max 160 (pool ceiling reached during 9 hours); plus a reference table of 16 legacy pages (66 % of legacy hits) and 10 API routes with p50/p95/p99/errors [recalled: memory note load-test-baseline]
- 2026-12-03: outbound calls measured: ~4 % of user requests call an external service (geodata, OCR, company registry, partner APIs); the user's idea: load-test usual behaviour with integrations stubbed, test integrations separately [recalled: memory note load-test-baseline]
- 2026-12-07: the user decided to enable Datadog APM on the new test server for the load tests: PHP tracer at the production version (1.13.0), off in the image, turned on at deployment only on servers with monitoring configured, default service names kept to reuse the production queries; reason: logs give no per-route timing for the API, and the test log index quota (100k/day) would cut a test; APM is billed per host, 9 used of 10 committed → no extra cost expected [verified: 14fcee5, d82343f, PR #43, Jira IDT-22098] [recalled: memory note apm-for-load-tests]
- 2026-12-07: API rate limit per real client ported to each instance's nginx (client restored from X-Forwarded-For, 20 r/s, burst 100, 8 concurrent, HTTP 429, verdict logged per request), then put in observation-only mode for the load tests [verified: 6ce4d25, d032e4b, PR #42; 95f2e24, PR #44; Jira IDT-21754]
- 2026-12-07: goal (a) fixed: new setup ≥ old test server at the same size; the load-test database goes on another server; process: reference → k6 script → runs (smoke, step-up, 1 h steady at 80 % of the knee, 4 h soak, ×3 spike, each 2–3×) → APM + host + k6 measures → pass criteria fixed before the runs → team report [recalled: memory note load-test-baseline]
- 2026-12-08: Jira epic "[INFRA] load and resilience tests" with 12 tasks (APM, k6 machine, design and criteria, database on another server, data, fake partners, k6 scripts, coordination, execution, analysis and report, cleanup with the rate limit back on, resilience), all assigned to the user, written in French [recalled: memory note load-test-baseline]
- 2026-12-08: k6 machine decided: a Bitbucket cloud runner and a manual pipeline in the deployment repository (the user wanted it in their repo), pinned k6 image, a smoke script; never the self-hosted runner on the tested server; 3 smoke runs passed; the cloud exit IP changes at every run, so no IP-based criterion: blocking is detected by comparing requests sent by k6 with requests received (own user agent) [verified: 3d8bdf7, 62878ed — on a branch, not merged] [recalled: memory note load-test-baseline]
- 2026-12-08: request mix based on November, chosen by the user to avoid the December sync noise: 19 working days, 5.49M requests ≈ 8.9 req/s; rescaled shares: cart 28 %, time tracking 27 %, order follow-up 23 %, lookups 13 %, reception 6 %, mobile and integrations 3 % [recalled: memory note load-test-baseline]
- 2026-12-08: scope correction by the user, who felt the work drifted into "tests stuff instead of infra stuff": step 1 = a weighted mix of real requests, read-only, fixed rate, logged-in test users; no screen-by-screen journeys, no browser recordings; step 2 = one or two safe writes once the test database exists; no dependency on the QA team's work [recalled: memory note load-test-baseline]
- 2026-12-08: load numbers and criteria approved (written in the design task): smoke 1 user 5 min; step-up from 2 req/s, +2 every 10 min, abort when errors >1 % for 1 min or p95 >3× the first step; steady 1 h at 80 % of the knee; soak 4 h; spike ×3 for 5 min; one session per virtual user (PHP session lock); estimated knee 6–12 req/s on 4 CPU; a p95 counts only if runs on the same server differ by <10 %; errors ≤0.1 % and not above current; drift = last vs first hour [recalled: memory note load-test-baseline]
- 2026-12-08: stage 1 changed by the user: the new server alone against the production baseline first; comparison with the old test server later; no hosting-provider dependency in the plan [recalled: memory note load-test-baseline]
- 2026-12-08: November baseline (same scope): 8.9 req/s average, minute p95 13.1 / p99 16.4 / max 45; legacy p50/p95/p99 0.61/2.76/7.2 s, API 0.42/3.18/13.1 s; errors 0.15 % legacy / 0.12 % API; CPU avg 34.5 %, hourly p95 56 %, max 86 %; load1 avg 5.8 on 16 CPUs; PHP-FPM active avg 12, p95 21, max 160; ~48 of 67.5 GB RAM free [recalled: memory note load-test-baseline]
- 2026-12-08: test data: the reference database is small (1,605 orders, 235k catalogue articles, 682 employees, 10k time entries); the user chose to generate load data with the developers' seed-data tool, PHP 7 instance first; seeded data disappear at the nightly restore [recalled: memory note load-test-baseline]
- 2026-12-14: a third, bare test machine became available (4 CPU / 8 GB, Debian 13); read-only connectivity checks: same subnet as the test server, route open, no provider firewall request needed; the user's idea: a dedicated load-test PostgreSQL, so the tests stop sharing the shared database server and seeded data survive [recalled: memory note third-test-server]
- 2026-12-15: decided: install PostgreSQL natively now (not wait for Docker), at the same version as the shared server (13.23), from packages checked against the signed index without adding an apt source (Puppet-managed host); cluster UTF8 / locale C like every test database, data on the data disk, access limited to the application server, settings copied from the shared server with memory scaled to 8 GB, checksums on [recalled: memory note third-test-server]
- 2026-12-15: reference database (565 MB) copied by a streamed pg_dump | pg_restore from the application server in 31 s (436 tables, identical row counts); round trip `select 1` ≈ 0.6 ms vs 0.5 ms on the shared server [recalled: memory note third-test-server]
- 2026-12-15: the user decided that the PHP 7 instance's database moves to the new server (they refused any new instance on the test server, "already heavy"); its database created from the reference (539 MB); nightly restore kept for now, seeded data to be protected by a snapshot database [recalled: memory note third-test-server]
- 2026-12-18: the provider's kernel change for Docker confirmed on the third machine (see server-preparation) [recalled: memory note third-test-server]
- 2026-12-29: test data: a production copy (39 GB) restored on the dedicated database server; the catalogue search tables, which the app builds itself, rebuilt with the app's own SQL for the two customer groups used by the test (about 50k and 281k rows, 23 and 163 MB, 3 indexes + analyze each; 24 s in total) [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: k6 weighted-mix script reviewed (weights cart 28, time 27, follow-up 23, lookups 13, reception 6, v2 3; one session per account and role, ids collected at run time, logins checked once in setup and never retried because 11 wrong passwords lock an account); the "one web session per user" check was found disabled in the code, so 17 accounts can hold many parallel sessions; PR opened with 3 topical commits [verified: PR #72, branch feature/IDT-22103-k6-load-test] [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: the user asked "does it send real emails?" before accepting a test on real customer data: three protections shown (all mail captured by the test mailbox; test-day redeploy rewrites user addresses; the test only reads) and the capture box's counter found capped at 9,999, so useless as proof → the newest message's timestamp is recorded instead; the user accepted the data-ownership risk on the condition of no impact on production or real users [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: the rewrite check found 2,693 non-email values (harmless) and 79 users with several addresses where only the last domain was rewritten, so a real address remained; cleaned in one guarded transaction (aborts unless exactly 79 rows); the same gap exists in the reset script of the deployment repository and the legacy repository, noted for later [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: the user asked how to tell whether the database is the bottleneck: decision table (CPU on each server, share of SQL time in APM, active queries and waits, FPM worker saturation); a read-only recorder (CPU, IO, connections, wait types every 10 s) started on the database server because it has no monitoring agent [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: DB host of the PHP 7 instance switched to the dedicated server (4 lines of the secrets file, backup kept as rollback) and a pipeline deploy (triggered by another merge) applied it; smoke test 27/27; migrations already at latest on the production copy [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: smoke run: all 17 logins accepted, 195 requests, 0 failures; p95 3.2 s overall (catalogue search 3.8 s), server time median 0.44 s / p95 1.95 s, the same order as production in November (0.42–0.61 / 2.8–3.2 s) [verified: pipeline #400]
- 2026-12-29: first step-up (2 req/s) stopped itself after 53 s by its own latency rule: 218 requests, 0 errors, but the catalogue search went from p95 3.8 s to 19.8 s; the recorder showed the database server at 8–27 % idle CPU, up to 22 % IO wait and 80–130 MB/s disk reads at only 2 req/s (4 CPU / 8 GB for a 39 GB database) → database is the limit for that query [verified: pipeline #401] [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the user decided to protect the database server: add a warm-up and a family filter so the catalogue search runs alone and last, and the other families are measured first; both added as pipeline settings, checked offline with `k6 inspect` [verified: commit d463bb2, PR #72] [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: run A (everything except the search, 10 min warm-up, step-up +2 req/s per 10 min): 90,437 requests over 2 h 08, 0 errors; clean up to 22 req/s (about 1.5× the production peak of 15 req/s), p95 1.08 s; app-server CPU 10 % → 52 %, no IO wait; at 24 req/s requests in flight jumped from ~15 to ~155 in 15 s and the run stopped itself; cause not yet proven (suspects: a database stall, the PHP-FPM limit of 32 workers per instance) [verified: pipeline #408] [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: APM checked for the analysis: the PHP 7 instance has never sent a web trace (testing PHP 8 instance: ~290k spans in the same days), so per-request breakdown is unavailable; the database's query statistics (pg_stat_statements) are used instead [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-29/30: the PHP 7 instance was not switched back to the shared database server the same evening, so the next night's automated QA run and the testers used an older copy of the data; found the next morning and put back on the open list [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the main database cost of run A traced to a missing index; indexes added on the test copy before the next runs (see database-missing-index); the PHP 7 tracing gap diagnosed (see php7-apm-tracing); next runs planned as the catalogue search alone, then a shortened run A at a fixed rate [recalled: nightly sweep, conversation of 2026-12-30]

## Diagnosis and root cause
- Production is CPU-bound: PHP CPU is the limit, not disk or memory (iowait ~0, RAM mostly free) [recalled: memory note load-test-baseline]
- Percentiles cannot be averaged and one 3-month rollup returns nothing, so long-window percentiles = hits-weighted mean of shorter windows, stated as such [recalled: memory note load-test-baseline]
- The API route is not in the PHP-FPM access log (all `index.php`), hence APM for per-route timing [recalled: memory note load-test-baseline]

## What was done
- Production traffic baselines (1 week, 3 months, November) and a per-page reference table, from Datadog logs and APM metrics, read-only
- APM tracing on the test platform at the production tracer version, switched by server configuration
- Rate limit ported, then in observation mode for the tests
- Test design: phases, load profile, abort rules and pass criteria fixed before any run; epic and tasks
- k6 smoke test on a cloud runner outside the tested server
- Dedicated PostgreSQL 13 server for load tests, reference data copied

## Results and numbers
- Production peak ~15 req/s; working-hours average 8.5–8.9 req/s; 25.2M requests over Sep–Nov [recalled: memory note load-test-baseline]
- APM hosts 9 → 10 after the change, at the commitment of 10 (no overage) [recalled: memory note datadog-log-bill]
- 3 k6 smoke runs passed on the cloud runner [recalled: memory note load-test-baseline]
- Without the catalogue search, the platform held 22 req/s with 0 errors (1.5× production peak); the catalogue search saturates the 4 CPU / 8 GB database server at ~2 req/s [verified: pipelines #401, #408]
- Reference database copied in 31 s; added latency ~0.1 ms vs the shared server [recalled: memory note third-test-server]

## Tools and technologies
Datadog (logs, APM metrics, dd-trace-php 1.13.0, notebooks), k6, Bitbucket Pipelines cloud runners, nginx (limit_req, real IP), PostgreSQL 13 (pg_dump / pg_restore, pg_hba, conf.d tuning), Debian, Jira

## Decisions by the user
- 2026-12-03: phase 1 (at least as good as production) before resilience; 3-month baseline [recalled: memory note load-test-baseline]
- 2026-12-07: APM on the test platform for the load tests [recalled: memory note apm-for-load-tests]
- 2026-12-07: load-test database on another server [recalled: memory note load-test-baseline]
- 2026-12-08: k6 on a cloud runner, pipeline in the deployment repository; November as the reference month; read-only weighted mix first; load numbers and criteria; new server vs production baseline first [recalled: memory note load-test-baseline]
- 2026-12-08: generate load data with the seed-data tool, PHP 7 instance first [recalled: memory note load-test-baseline]
- 2026-12-15: native PostgreSQL 13.23 on the third machine; PHP 7 instance's database moved there [recalled: memory note third-test-server]
- 2026-12-29: run the test on a production copy, accepted because it has no impact on real production or users; no real email may leave (checked three ways) [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-30: protect the database server: the heavy search runs last and alone; other families measured first [recalled: nightly sweep, conversation of 2026-12-30]

## What the user refused or ruled out
- Functional, screen-by-screen journeys and browser recordings as the first load test [recalled: memory note load-test-baseline]
- Running the load generator on the tested server's own runner [recalled: memory note load-test-baseline]
- Depending on the QA team's test work [recalled: memory note load-test-baseline]
- Any new instance on the test server [recalled: memory note third-test-server]
- Running the two test servers at the same time during a test [recalled: memory note load-test-baseline]

## Lessons / reusable patterns
- Start a load test from a measured production profile; pick a quiet reference month
- Fix abort rules and pass criteria before the first run; repeat runs and check their spread
- Keep the load generator outside the system under test; detect blocking by sent vs received counts
- Same database version as production for a fair comparison; isolate test data from nightly resets
- Keep a load test about infrastructure capacity, not functional coverage
- Put a recorder on any server that has no monitoring before the test; decide beforehand which signals separate "app server limit" from "database limit"
- Run the heaviest family separately and last, with a warm-up, so a cold cache does not distort the first step and one query does not stop the whole test
- When test data comes from production, verify the anonymisation (count what is left) and do not rely on a counter that may be capped
- Write down the switch-back of a temporary configuration with a time, and check it the next morning

## Evidence (private)
Commits 14fcee5, d82343f (PR #43), 6ce4d25, d032e4b (PR #42), 95f2e24 (PR #44), 3d8bdf7, 62878ed (k6 branch, not merged); Jira epic IDT-22102 with IDT-22098, IDT-22103 … IDT-22113; IDT-21754 (rate limit, developers' feature ported by the user); 2026-12-29/30 additions: PR #72 (branch feature/IDT-22103-k6-load-test, commit d463bb2), pipelines #400 (smoke), #401 (first step-up), #408 (run A); Jira IDT-22103, IDT-22108, IDT-22111

## Open questions for the user
- Has the PHP 7 instance been switched back to the shared database server, and has the k6 branch (PR #72) been merged?
- Run B (catalogue search alone, last), the steady, soak and spike runs: done? What caused the freeze at 24 req/s (database stall or the FPM worker limit)?
- Was the PHP 7 web-tracing gap investigated?
- Was the production copy deleted from the test database server afterwards, as agreed?
- Is the team report written, and to whom was it presented?

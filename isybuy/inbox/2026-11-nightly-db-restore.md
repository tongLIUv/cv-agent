# Nightly database reset of the test instances, the outage it caused, and the reference database switch
Period: 2026-11-30 → 2026-12-31
Domains: databases, ci-cd, observability
Keywords: PostgreSQL, CREATE DATABASE TEMPLATE, Bitbucket Pipelines, scheduled pipelines, Docker Compose, PHP-FPM, Doctrine migrations, test data management, database refresh, PHP 8 migration, legacy migration, configuration as code, root cause analysis, DevOps
Proposed role: led, implemented — infra decisions within the user's authority (role rule), delivered in the deployment repository; the user asked for the nightly reset, chose the schedule and the no-backup rule, approved moving the times around the QA runs, chose the fix options (no graceful wait) and asked to keep the production-copy database out of the nightly reset; scripts written with an AI agent

## Context
On the old test environment the reference database was copied into the test database every night, so the QA suite always started from known data. The new instances had no such job: test data kept accumulating. A shared PostgreSQL server hosts a reference database and one database per instance.

## Events
- 2026-11-30: user: "I'd like to make the php7 and php8 have the same behavior than [the old test environment] which means the restore every night, is it possible ?"; "Let's run it at 00 for [the PHP 7 instance] and [the PHP 8 instance] at 1am ... i think the old copy can be deleted right ?" [recalled: transcript 2026-11-30]
- 2026-11-30: restore task and script: the instance database is replaced by a copy of the reference database (CREATE DATABASE … TEMPLATE), then migrations and reset run; two custom pipelines [verified: 1477114, bfc4b84, PR #36]
- 2026-12-01: the restore never ran by itself: a custom pipeline needs a schedule, and none existed; at the user's request both were run by hand (~8 s each) and schedules created through the API; moved the same day (user approved) to 00:40 and 00:50 UTC, clear of the QA runs [recalled: memory note nightly-db-restore] [verified: eed07d4, PR #38 still open]
- 2026-12-08..14: every night the PHP 8 instance showed a maintenance page instead of login for 7–15 minutes after the restore; a QA colleague had added a wait step in the tests [recalled: memory notes night-not-ready, php8-test-parity]
- 2026-12-15: root cause from server logs: the restore cuts DB connections, the legacy layer uses persistent PostgreSQL connections (one per PHP-FPM worker) and auto-reset is off, so each worker's first request fails once; fix: reload PHP-FPM after the restore; the user decided no graceful wait for running requests (nightly only) [verified: 197b17e, PR #49] [recalled: memory note night-not-ready]
- 2026-12-17: verified: the QA run found the login page ready after 4 s, like the other environments [recalled: memory note night-not-ready]
- 2026-12-18: a 68 GB copy of a production-data database added to the PHP 8 instance's database list for mobile-development tests (created with CREATE DATABASE … TEMPLATE) [verified: 3ae453f, 627f182, PR #57]
- 2026-12-21: nightly run limited to the default database, so the production copy is not migrated and reset every night (testers' changes were being reverted); deployments still handle every database [verified: 594b050, PR #59]
- 2026-12-31: checked through the Bitbucket Pipelines API that the scheduled nightly restore of the PHP 8 instance's test database from the shared reference database succeeded every night 12-20..12-31 (~8 s each); the log shows the template copy, the swap, schema migrations, the reset script and the PHP-FPM reload [verified: nightly pipeline log, see Evidence]
- 2026-12-31: compared with the old test server: a cron job at 23:00 duplicated the reference database into several test databases and kept an `_old` copy; a 20:30 pg_dump was not used by the reload; the old setup also exposed the reference database itself in the application's database switch ("de référence"), so testers maintain master data there [verified: legacy scripts read in session]
- 2026-12-31: user: replicate that mechanism on the new Docker test server; the reference database added as a second selectable database ("de référence") for the PHP 7 and PHP 8 instances, by configuration only (instance platform.env); the reference database stays outside the instance's migration/reset prefix, so deployments and the nightly job never touch it; trade-off documented: PHP 8 code on a database whose schema follows the PHP 7 code may fail on pages that need PHP 8 migrations [verified: deployment repository branch, uncommitted at time of drafting, see Evidence]
- 2026-12-31: noted, reported, not fixed: the old test server's scripts keep database credentials in plain text in the repository [verified: legacy scripts read in session]

## Diagnosis and root cause
- The reference database keeps growing by design: the QA team's scripts add the data set of each green API test to it, also at night; a no-write window around the restore was not agreed [recalled: memory note nightly-db-restore]
- Missing schedule: Bitbucket custom pipelines do not run without an explicit schedule; the schedule API can only toggle, so a cron change means create-then-delete [recalled: memory note nightly-db-restore]
- Nightly outage: persistent connections (pg_pconnect) left dead after the database was replaced; one failure per idle worker, so the wait depended on the number of idle workers, not on time [verified: PR #49]

## What was done
- Re-runnable restore task per instance, scheduled at night, with the deployment history updated
- PHP-FPM reload (USR2) at the end of the restore
- Database-scoped reset for the nightly job
- Reference database exposed as a second selectable database in each instance's database switch, by configuration only, kept outside the migration/reset scope (2026-12-31)

## Results and numbers
- Restore ~8–10 s per instance [recalled: memory note nightly-db-restore]
- Nightly unavailability 7–15 min → login ready in 4 s [verified: PR #49] [recalled: memory note night-not-ready]
- Production-copy database: 68 GB, created by template [verified: PR #57]
- 12 consecutive successful nightly restores (12-20..12-31), ~8 s each [verified: nightly pipeline log, see Evidence]

## Tools and technologies
PostgreSQL (CREATE DATABASE TEMPLATE, persistent connections), PHP-FPM signals, ADOdb, Doctrine migrations, Bitbucket Pipelines schedules and API, Docker Compose, env-file configuration, shell

## Decisions by the user
- 2026-11-30: nightly restore like the old environment; times at night; no copy of the previous database kept (quotes above)
- 2026-12-01: schedules moved to 00:40/00:50 UTC [recalled: memory note nightly-db-restore]
- 2026-12-15: reload without process_control_timeout [recalled: memory note night-not-ready]
- 2026-12-21: nightly reset only on the default database [recalled: memory note nightly-db-restore]
- 2026-12-31: replicate the old server's "de référence" database switch on the new Docker test server, for both PHP 7 and PHP 8 instances, accepting the PHP 8 schema trade-off [verified: deployment repository branch, see Evidence]

## What the user refused or ruled out
- Keeping a backup of the replaced test database [recalled: transcript 2026-11-30]
- A graceful-reload timeout for a nightly job [recalled: memory note night-not-ready]

## Lessons / reusable patterns
- Persistent DB connections break silently when the database is replaced; recycle the workers after the swap
- Scheduled pipelines need an explicit schedule object; verify the first run happens
- Scope destructive nightly jobs to exactly the data the tests need
- When migrating a legacy environment, inventory what testers actually use (here the reference database in the app's switch), not only the scheduled jobs
- Keep the shared master database outside every automated migrate/reset scope; expose it read-write only by explicit configuration

## Evidence (private)
Commits 1477114, bfc4b84, eed07d4, 197b17e, 3ae453f, 627f182, 594b050; PR #36, #38 (open), #49, #57, #59; Bitbucket pipeline #415 (nightly restore log, 2026-12-31); branch feat/testci-ref-switch in the deployment repository (SWITCH_DB_BASE_NAME in the instances' platform.env, uncommitted on 2026-12-31)

## Open questions for the user
- Why was the PHP 7 instance (restored at 00:40 with the same settings) not affected? Still open in the notes.
- Is PR #38 (schedule comment) to be merged or closed?
- Reference database switch: committed, merged and tested on both instances? Should the plain-text credentials in the old scripts be raised with the team?

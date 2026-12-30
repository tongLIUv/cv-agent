# Deploying the PHP 7 and PHP 8 test instances on the new Docker server
Period: 2026-11-04 → 2026-12-08
Domains: containers, databases, infrastructure, documentation
Proposed role: led, implemented — the user's proposals approved by the manager (separate URLs and host names, 05/11: "C'est parfait") and the 16/11 deploy milestone of the plan approved on 28/10; the user ran the deployment on the server (secrets, JWT keys, database and broker requests, first logins), proposed the URL scheme, chose the naming, the isolation rules and cron containers, and asked to turn the first deployment into a reusable runbook; configuration files written with an AI agent

## Context
The main PHP application was being migrated from PHP 7 to PHP 8. The QA team needed both versions running side by side on the new Docker recette server, each with its own public name, database, broker vhost and cache keys, while sharing the managed database server, Redis and RabbitMQ.

## Events
- 2026-11-04: the user proposed deploying PHP 8 and PHP 7 on separate URLs, and for Redis and the other managed services "Sinon je le lance en docker" (run them in containers if the managed services were not available); the manager asked for a dedicated meeting [verified: Teams 04/11 with manager]
- 2026-11-05: meeting on the new test environment, the managed services and the URLs (invitation only, content not known; the infra choices in place after it were decided by the user [recalled: user statement 2026-12-28]) [verified: email invitation 05/11]
- 2026-11-05: the user proposed the PHP 8 / PHP 7 host names for the DNS request to the provider; manager: "C'est parfait" [verified: Teams 05/11 with manager]
- 2026-11-05: names and folders decided: the PHP 8 instance takes the main test name, the PHP 7 one a temporary name; folders named after the URL (the user picked option "B") [recalled: memory note recette-hostnames] [verified: c64768b, 00dc707]
- 2026-11-05: isolation: own database and own RabbitMQ vhost per instance on the shared servers — user correction: "oh non, the recette share with [the old test instance]'s database which means it shares with [its] dataserver, not the same database" [recalled: transcript 2026-11-05] [verified: 570d0f9, PR #11]
- 2026-11-05: cache isolation — user: "i don't want them read and write each others cache, give a prefix for it"; finding: Redis keys are already prefixed by the database name [recalled: transcript 2026-11-05] [verified: eb67325]
- 2026-11-10: the user asked whether one Redis database is enough; the manager said no (the application uses specific database numbers) and upgraded the managed Redis plan [verified: Teams 10/11 with manager]
- 2026-11-10: instances moved to the managed-service stack and new databases [verified: 351f187, cd966db, 11fb4be]
- 2026-11-11/12: PHP 7 instance deployed; PHP 8 instance deployed on 2026-11-12 as the first run of the new deploy-instance runbook and skill, its shared secrets copied from the PHP 7 one [recalled: memory note recette-instances-state] [verified: ddb1974]
- 2026-11-12: meeting actions: a developer provides the PHP 8 branch name; the user sets up the PHP 8 Docker environment; the PHP 7 environment is to be tested (the infra action, the PHP 8 Docker environment, was decided by the user [recalled: user statement 2026-12-28]) [verified: Teams meeting chat 12/11]
- 2026-11-12: user: "the deployment are all in place, our next step is to transform what we do to deploy an isntance so that next time when i deploy php8 it will take less time" [recalled: transcript 2026-11-12]
- 2026-11-16: the user deployed the scheduled jobs (crons) as Docker containers instead of using the server-scripts repository [verified: Teams 16/11 with manager]
- 2026-11-23: broken header icons: the code appends ~40 paths with their own leading slash to the instance path; at the root this gives `//path`, read by browsers as another host; fixed with `IBAT_URL=/./` without touching the code [verified: 5cdea6a, PR #25]
- 2026-11-24: workers: one process per transport as on the old environment vs. a single worker; the user "pick B" (one container per transport) on a separate branch, never merged [recalled: transcript 2026-11-24, memory note open-deployment-decisions]
- 2026-11-25: seed-data API allowed on each instance's own database for the automated tests [verified: c7a0f80, 6382120, PR #31]
- 2026-12-08: worker load measured on 14 days of Datadog data: single worker busy 3 min (238 messages) and 7 min (519 messages), longest message 4 s, ~40–50 MB RSS → one container per transport not needed on recette; decision left for production data [recalled: memory note open-deployment-decisions]

## Diagnosis and root cause
- Double-slash URLs: application convention `IBAT_URL` with both slashes + ~40 call sites adding their own; production path mode hides it, root mode breaks it [verified: PR #25]
- Seed-data refused: allow-list variable empty by default [verified: PR #31]

## What was done
- Per-instance values (platform.env, crontab, nginx config) on top of the shared template; secrets and JWT keys only on the server
- Own database, broker vhost/user, cache namespace per instance on shared managed services
- Deploy-instance runbook and AI skill: values and secrets example, DB and broker requests, secrets file, checks, pipeline run, smoke test, migrations, first login

## Results and numbers
- Two instances live on 2026-11-12, redeployed automatically on every push from then on [recalled: memory note recette-instances-state]
- Second instance deployed with the runbook the same day as the first finished [verified: ddb1974 dated 2026-11-12]

## Tools and technologies
Docker Compose, Traefik, PHP-FPM, nginx, PostgreSQL (shared server), RabbitMQ vhosts, Redis, Symfony Messenger, supercronic, JWT keys

## Decisions by the user
- 2026-11-04: separate URLs for PHP 8 and PHP 7; managed services in containers as a fallback (proposal) [verified: Teams 04/11 with manager]
- 2026-11-05: PHP 8 / PHP 7 host names for the DNS request, approved by the manager [verified: Teams 05/11 with manager]
- 2026-11-05: folders named after the URL (option B) [recalled: memory note recette-hostnames]
- 2026-11-05: separate databases on the shared DB server; cache keys must not collide (quotes above)
- 2026-11-12: infra meeting actions: the user sets up the PHP 8 Docker environment, the PHP 7 environment is tested [verified: Teams meeting chat 12/11] — decided by the user [recalled: user statement 2026-12-28]
- 2026-11-12: turn the first deployment into a runbook/skill (quote above)
- 2026-11-16: crons as Docker containers instead of the server-scripts repository [verified: Teams 16/11 with manager]
- 2026-11-24: one container per worker transport, on a branch (quote "yes pick B and prepare on another branch") [recalled: transcript 2026-11-24]

## What the user refused or ruled out
- Sharing a database between the two instances [recalled: transcript 2026-11-05]
- Locking in production choices (worker model, URL mode, customer server split) before having production data [recalled: memory note open-deployment-decisions]

## Lessons / reusable patterns
- The first manual deployment is the draft of the runbook: write it down while doing it
- Isolate tenants on shared services by database, vhost and key prefix, not by separate servers
- Measure worker load before multiplying containers
- Fix legacy URL quirks in configuration when the code fix is risky

## Evidence (private)
Commits c64768b, 00dc707, 570d0f9, eb67325, 351f187, cd966db, 11fb4be, ddb1974, 5cdea6a, c7a0f80, 6382120; PR #11, #25, #31; worker branch (uncommitted work, not merged); Jira IDT-16092 (PHP 8 image trigger), epic IDT-12219 (PHP 8)

## Open questions for the user
- How long did the first instance take vs. the second one with the runbook (hours)?
- Is the "one container per transport" branch still planned for production?

# Skipping no-op deployments with a state fingerprint, and running admin PHP commands as the application user
Period: 2026-12-29 → 2026-12-30
Domains: ci-cd, containers, databases
Keywords: Bitbucket Pipelines, Docker Compose, deployment, idempotent deploy, change detection, fingerprint, skip unchanged, database migrations, www-data, file ownership, PHP-FPM, Symfony console, CI/CD
Proposed role: decided — the user asked that comment-only changes deploy nothing and no database step, and decided which user commands run as; implementation written by an AI agent in the background and not yet run on a real server

## Context
In the deployment repository a merge with only comment changes still redeployed instances and ran the database reset or migration step, which on the test platform resets testers' data. The user wanted deployments to do nothing when nothing changed.

## Events
- 2026-12-29: the user decided that comment-only changes must not deploy or touch the database, and asked to restrict the comment rules to code-writing guidelines (update comments when code changes, keep comments next to code, comment only when necessary) [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: the user asked to verify which user runs PHP in the containers before approving a change to admin commands: master process root, request workers www-data, worker/cron/deploy containers www-data, application files and cache owned by www-data; `docker exec … php` without `-u` therefore runs as root and can leave root-owned cache or log files that lock out the web user [verified: compose and Dockerfile read by the agent, 2026-12-29] [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: the three review corrections accepted by the user (C1 rebased pull request, C2 `-u www-data` on admin commands, C3 committed) and the comment rule added to the agent instructions [verified: PR #38] [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: skip-no-op design delivered on a branch, uncommitted: after each successful full deploy a fingerprint is written (app image ID rather than tag, config folder, resolved compose config with secrets inlined, secrets files, server environment, deploy scripts, exported variables); the next deploy recomputes it and checks each live container is running, healthy, on that image and config; identical → skip data step, migrations/reset and compose up and log the reason; any difference, unknown or missing → full deploy with the reason; the fingerprint is deleted before a deploy and after a failure (smoke test included); `FORCE_DEPLOY` forces, any value other than false counts as true so a typo deploys rather than skips; repository checks and the pipeline schema pass, no real deployment run yet [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-30: the user approved committing the runbook correction: the two manual PHP commands in the deployment documentation now run as the application user [verified: PR #76]

## Diagnosis and root cause
- Root-owned files from admin commands are a real failure mode: the web user can no longer write the cache; the Dockerfile already worked around one such file [verified: Dockerfile comment, 2026-12-29]
- Redeploying on every merge is wasteful and, with a reset step, destructive for testers' data [recalled]

## What was done
- Verification of the runtime user model; admin commands changed to run as the application user
- Fail-safe change detection for deployments (skip only when everything is provably identical)

## Results and numbers
- Design checked statically (repository checks, pipeline schema); not yet measured on a server [recalled]

## Tools and technologies
Bash, Docker Compose, Bitbucket Pipelines, PHP-FPM, Symfony console, Doctrine migrations

## Decisions by the user
- 2026-12-29: no deployment and no database step for comment-only changes [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: restrict the rule about comments to guidelines for writing code [recalled: nightly sweep, conversation of 2026-12-29]

## What the user refused or ruled out
- Broad rules about comments beyond code-writing guidelines [recalled: nightly sweep, conversation of 2026-12-29]

## Lessons / reusable patterns
- Fail-safe skip logic: unknown, missing or different means full deploy; delete the marker before and after a failure
- Fingerprint the image ID, not the tag, and include secrets and configuration so a silent change cannot be skipped
- Run admin commands as the same user as the service
- Force switches should fail toward doing the work

## Evidence (private)
PR #38 (rebased and updated); the skip design is on a local branch, no commit at that time

## Open questions for the user
- Was the skip logic committed, reviewed and run on a real deployment? What did the first skipped deploy log?
- Was PR #38 merged?

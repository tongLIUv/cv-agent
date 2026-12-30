# Diagnosing a recurring "must be owner of schema" error in the database reset step, and deciding to leave it
Period: 2026-12-29 → 2026-12-30
Domains: databases, ci-cd
Keywords: PostgreSQL 13, schema ownership, ALTER SCHEMA OWNER, psql ON_ERROR_STOP, deployment logs, log noise, root cause analysis, risk assessment, test database reset, DevOps
Proposed role: decided — the user asked for the cause, accepted the evidence that it is harmless and chose to leave the script unchanged; investigation by an AI agent in the background

## Context
Every deployment of the test instances printed `must be owner of schema public` once per database in the database reset step, and the deployment carried on and succeeded. The reset script was copied from the legacy repository.

## Events
- 2026-12-29: the user asked to check the cause; a background agent traced it: the loop over all databases of the instance runs the reset script as the application's database role, which owns the databases and application schemas but not `public` (owned by the superuser, because databases are copies of a reference database); on PostgreSQL 13 only the owner or a superuser can hand a schema over [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: why it is harmless: error-stop is deliberately off (as on the old servers), so the remaining lines run (other schemas, email and payment-setting changes, grants); every role can create objects in `public` on PostgreSQL 13 and the tables already belong to the application role; migrations and smoke tests pass; the same error appeared at every deployment and nightly restore since November [verified: pipeline #386 logs, #399] [recalled: nightly sweep]
- 2026-12-30: why the other six identical statements succeed (the schemas already belong to that role); when it would matter (a migration that recreates or drops `public`); real cost = a red line people learn to ignore [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the user decided to keep the script as it is [recalled: nightly sweep, conversation of 2026-12-30]

## Diagnosis and root cause
- Ownership mismatch of one schema versus the script's assumption of a superuser run, inherited from the legacy script [verified: code and logs read 2026-12-29]

## What was done
- Traced the statement to the line, the role and the ownership; assessed impact; documented the one scenario where it would matter

## Results and numbers
- Two errors per deployment on one instance (two databases), one on the other; none affects results [verified: logs of pipeline #386]

## Tools and technologies
PostgreSQL 13, psql, Bash deployment scripts, Bitbucket Pipelines logs

## Decisions by the user
- 2026-12-30: keep the failing line; no change [recalled: nightly sweep, conversation of 2026-12-30]

## What the user refused or ruled out
- Granting superuser rights or changing schema ownership for a harmless line [recalled: nightly sweep]

## Lessons / reusable patterns
- An error that never changes results still needs a reasoned verdict: who runs it, what it needs, what would break it
- Copied legacy scripts carry assumptions about the user that ran them
- The cost of a tolerated error is that a different one hides next to it

## Evidence (private)
Pipelines #386, #399; the instance template's database reset script (line 6) and deploy-databases script

## Open questions for the user
- Should line 6 be removed one day to clean the logs?

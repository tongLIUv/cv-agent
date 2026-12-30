# Automated dependency updates with self-hosted Renovate, and their CI cost
Period: 2026-12-29 → 2026-12-30
Domains: ci-cd, containers, security, cost
Proposed role: decided, implemented — the user set the plan (pin first, then automated updates), chose self-hosted over the hosted app, accepted the cloud-runner proposal after the trade-off, chose the grouping, rejected a per-merge rerun habit, created the tokens, variables and schedule; configuration written with an AI agent

## Context
After all versions in the deployment repository were pinned (see the app-images topic, 2026-12-29), nothing would update by itself any more, including security fixes. The user asked for "a renovate solution": a bot that proposes newer versions as pull requests. The application's own libraries (Composer, npm) live in the developers' repositories and stay out of scope.

## Events
- 2026-12-29: the user asked how Renovate would work: does it change Composer or code, does it deploy, what does the pipeline check, when does it open a pull request [recalled: transcript 2026-12-29]
- 2026-12-29: decision: self-hosted Renovate (own pipeline and token) rather than the hosted app, for a health-data hosting context [recalled: transcript 2026-12-29]
- 2026-12-29: runner choice explained and accepted: Bitbucket cloud runners rather than the on-premise test-server runner (a shell runner cannot start the Renovate image, every lookup would go through the hosting proxy, and Renovate needs no access to the servers) [recalled: transcript 2026-12-29]
- 2026-12-29: configuration merged: one pull request per dependency, 7-day release age, at most 5 open, no automerge, rebase only on conflict, managers for Dockerfiles, compose templates, pipeline images and Terraform, regex managers for PECL extensions, libssh2 and php-rar read from GitHub tags; PHP limited to patch releases, no majors for the frozen PHP 7 image or Node, checksum-pinned downloads left manual; validated with the Renovate config validator and a local dry run (22 updates detected, filters as intended) [verified: 71110e8, 8e16c4e, PR #70, pipeline #390]
- 2026-12-29: cost asked by the user, measured from the Bitbucket API (billed build seconds): November ~1,430 min, December 1–29 ~1,880 min; one image build ~20–25 billed min (double-size step); Renovate estimated at +200–500 min/month (each runtime update ≈ 90 min: pull request build + main build; infrastructure updates ~1 min); levers listed: monthly runs, grouping, builds on the own runner [verified: Bitbucket API figures 2026-12-29] [recalled: transcript 2026-12-29]
- 2026-12-30: the user raised the combination risk: two pull requests can each pass alone and fail together, since an open pull request keeps a result built against the old main; options weighed (rerun the next pull request before merging, group dependent updates, rebase on every change); the user chose grouping and rejected the rerun habit as too much effort, the main pipeline remaining the integration safety net [recalled: transcript 2026-12-30]
- 2026-12-30: groups added from what really depends on what in the Dockerfiles: the extension installer with the five PECL extensions it builds (the pair that broke on 2026-12-29), libssh2 with ssh2 (compiled against it); php-rar left alone (built from its own tag) [verified: f78b819, PR #70, pipeline #405]
- 2026-12-30: the user created the Bitbucket repository access token, a read-only GitHub token (public repositories, no permissions), both as secured variables, and the weekly schedule; first run due 2027-01-04 [verified: Bitbucket API (variables and schedule present) 2026-12-30]

## Diagnosis and root cause
- Pinned without updates = frozen, security fixes included; unpinned = builds that change by themselves (the 2026-12-29 break). Automated, reviewed updates resolve both.
- A green pull request is only proven against the main it was built on: dependent updates must travel together.

## What was done
- Self-hosted Renovate as a scheduled custom pipeline, config as code (renovate.json5) with a comment per rule
- Update policy: release age, PR limit, majors and minors restricted where a version jump is a decision, not a routine
- Dependent updates grouped; README section in the team's language
- CI cost measured and estimated before switching it on

## Results and numbers
- 22 updates detected on the dry run; first expected: extension installer + redis together, ssh2, Composer, then infrastructure images [verified: PR #70 description]
- CI usage baseline: ~1,430 / ~1,880 billed min per month; Renovate +200–500 min/month estimated [verified: Bitbucket API 2026-12-29]

## Tools and technologies
Renovate (self-hosted, Docker image), Bitbucket Pipelines (custom pipelines, schedules, secured variables, repository access tokens), GitHub fine-grained tokens, Docker, PECL, Terraform

## Decisions by the user
- 2026-12-29: pin → compatibility → Renovate, in that order [recalled: transcript 2026-12-29]
- 2026-12-29: self-hosted Renovate; cloud runners accepted after the trade-off [recalled: transcript 2026-12-29]
- 2026-12-30: group dependent updates; no rerun-before-merge habit [recalled: transcript 2026-12-30]
- 2026-12-30: GitHub token on the user's own account, public read-only, no expiry [recalled: transcript 2026-12-30]

## What the user refused or ruled out
- Rerunning every next pull request before merging (too much effort for the gain) [recalled: transcript 2026-12-30]
- Renovate on the application repositories (developers' scope) [recalled: transcript 2026-12-29]

## Lessons / reusable patterns
- Pin first, then automate updates; one pull request per dependency, grouped only where versions depend on each other
- A pull request's green result is relative to the base it was built on
- Measure CI minutes from the API (billed seconds include the step size multiplier; self-hosted runners are free) before adding scheduled jobs
- Keep updates that need a decision (runtime minor/major) out of the bot

## Evidence (private)
Commits 71110e8, 8e16c4e, f78b819; PR #70 (merge e3c022e); pipelines #390, #405, #407; Bitbucket API (build_seconds_used per pipeline, variables, schedules) 2026-12-29/30

## Open questions for the user
- First run on 2027-01-04: which pull requests did it open, and did both tokens work?
- Will the GitHub token move to a shared account later?

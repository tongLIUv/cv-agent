# Making the new environment pass the QA end-to-end suite: layer-by-layer failure analysis
Period: 2026-11-25 → 2026-12-15
Domains: containers, observability, collaboration, documentation
Proposed role: led, implemented — infra investigation and fixes within the user's authority (role rule); the manager routed the application follow-ups to colleagues (25/11); the user drove the investigation with an explicit method (causes first, by layer, no quick fixes), decided which findings became tickets and how they were written, and wrote a fix in the QA repository themselves; analysis and infra fixes done with an AI agent

## Context
The QA team runs Playwright end-to-end suites every night against the old test environment and the two new Docker instances (PHP 7 and PHP 8). To be trusted, the new environment had to fail no more than the old one, and every remaining failure had to be attributed: setup error, possible improvement, or application bug. The QA suite names its environments differently from the deployment repository (its main test name is the old environment; the new PHP 8 instance has another name there), which the user mapped to read the results correctly [recalled: memory note qa-env-names].

## Events
- 2026-11-25: seed-data API refused on the new instances (404 on PHP 8, 403 on PHP 7); the user found a missing entry and credentials for the instance databases in the application's configuration (empty allow-list) → enabled per instance database; the manager routed the follow-up to a colleague (seed data) and a developer (PHP 8) [verified: PR #31] [verified: Teams 25/11 with manager]
- 2026-11-25: PHP 7 instance automated run: 18 of 316 cases red (who ran it is not stated) [verified: Teams 25/11]
- 2026-11-26: method set by the user: "Then the possible reasons, don't propose the fix yet"; "i am a devops, so i need to know which layer has the problem actually and the workflow"; "I don't want to make it quick, i just want to investigate and know the cause to see if there is errors in the set up or the evident improvments that i can do" [recalled: transcript 2026-11-26]
- 2026-11-26: the user confirmed on the server that compiled Twig templates from 2026-11-13 were still in the shared tmp volume across deployments (stale code) → Twig cache moved to a tmpfs, smoke test checks it [recalled: transcript 2026-11-26] [verified: 8aa2d3d, 77b322b, 2bc0525, PR #32]
- 2026-11-26: logging gaps found during the analysis (Traefik rejections, durations, Symfony errors) fixed (see log quality topic) [verified: PR #33, #34]
- 2026-11-26: the user sent the manager their view on the blocking test pipeline and on the design of the automated tests [verified: Teams 26/11 with manager]
- 2026-11-27: the mail catcher used to debug the test emails; slow tests investigated [verified: Teams 27/11]
- 2026-11-27: legacy mails never sent: the legacy mailer reads a hard-coded 127.0.0.1:1025 (the mail catcher of the old server); fixed in the image entrypoint from the standard mailer DSN, without code change; mail catcher raised from 500 to 10,000 messages [verified: 4430dd7, 22e6415, PR #35]
- 2026-12-02: PHP 8 instance reached parity: 3 failures, the same 3 as PHP 7 and the old environment (was 18 the night before, after the front branch caught up) [recalled: memory note php8-test-parity]
- 2026-12-02: user: "now we prefere stay at the current infra. So we would like to prove the perfomance, the charge of traffic" → PHP 8 topic parked, next goal load proof [recalled: transcript 2026-12-02]
- 2026-12-03..07: the old environment's nightly run hit the 12,600 s step limit with hundreds of tests not run: the mail-catcher polling downloaded the whole shared mailbox every 2 s and froze Playwright workers; prototype watchdog proved a frozen worker can be killed in seconds [recalled: memory note php8-test-parity]
- 2026-12-07: the user committed a watchdog thread that kills a frozen Playwright worker in the QA repository [verified: QA repo 27b09a2f, 3dd2c70b, IDT-22094, authored by the user]
- 2026-12-07: two file-storage failures traced to the image layout (vault downloads via nginx internal redirect with no matching location; partner uploads falling into the code root) → fixed in nginx config and entrypoint, application bug left to developers [verified: 02125dd, 749fda0, PR #45]
- 2026-12-14: PHP 8-only failures traced in logs to application code; 4 Defect tickets created at the user's request; the user refused tickets for failures without a PHP exception in the logs and wants no solution written in tickets [recalled: memory note php8-test-parity] [verified: Jira keys IDT-22196..IDT-22199 recorded in memory]
- 2026-12-14: found: translation files are not part of the image and not on a volume, so the instances fall back to French strings — a storage gap like the family images [recalled: memory note php8-test-parity]

## Diagnosis and root cause
- Stale compiled templates: Twig cache on a persistent shared volume [verified: PR #32]
- Missing legacy mails: hard-coded SMTP address valid only on the old server [verified: PR #35]
- File features: legacy code assumes the old disk layout [verified: PR #45]
- Old environment timeouts: test-harness polling pattern, not infrastructure [recalled: memory note php8-test-parity]
- Remaining PHP 8 failures: application code (null method checks, serializer types, dev-only templates) [recalled: memory note php8-test-parity]

## What was done
- Failure triage per layer (proxy, web, PHP, storage, mail, data, test harness) with log evidence
- Infra fixes in the image/entrypoint/nginx only, never in the application code
- Tickets for developers in French, symptoms and evidence only

## Results and numbers
- PHP 7 instance: 18 of 316 cases red on 2026-11-25 [verified: Teams 25/11]
- PHP 8 failures 18 → 3 (parity with PHP 7 and the old environment) on 2026-12-02 [recalled: memory note php8-test-parity]
- Nightly 7–15 min login outage of the PHP 8 instance fixed by PR #49 and verified on 2026-12-17 (see nightly restore topic)
- Mail catcher capacity 500 → 10,000 messages [verified: PR #35]
- Old environment: mail tests from 20 min–1.5 h down to ~4 min after the QA-side fix (by a QA colleague) [recalled: memory note php8-test-parity]

## Tools and technologies
Playwright, Bitbucket Pipelines, Datadog logs, Docker, PHP 7/8, Symfony, Twig, PHPMailer, nginx X-Accel-Redirect, Mailpit/Maildev, Jira

## Decisions by the user
- 2026-11-26: investigate causes before fixes, by layer (quotes above)
- 2026-11-26: written view to the manager on the blocking test pipeline and the test design (proposal) [verified: Teams 26/11 with manager]
- 2026-12-02: stay on the current infra for now; next goal performance proof (quote above) — decided by the user [recalled: user statement 2026-12-28]
- 2026-12-14: tickets only with a PHP exception as evidence; no solutions in tickets [recalled: memory note php8-test-parity]

## What the user refused or ruled out
- Quick fixes without understanding the cause [recalled: transcript 2026-11-26]
- Tickets without evidence in the logs [recalled: memory note php8-test-parity]
- Changing application code from the infra side [recalled: memory note logging-gaps]

## Lessons / reusable patterns
- Compare the new environment against the old one on the same suite; only the difference is yours
- Sort each failure: setup error / improvement / application bug, with evidence
- Persistent volumes must not hold compiled code caches
- Legacy hard-coded endpoints can be bridged in the entrypoint until the code reads the environment

## Evidence (private)
Deployment repo 8aa2d3d, 77b322b, 2bc0525, 4430dd7, 22e6415, 02125dd, 749fda0; PR #31, #32, #33, #34, #35, #45. QA repo 27b09a2f, 3dd2c70b (IDT-22094). Jira Defects IDT-22196, IDT-22197, IDT-22198, IDT-22199 (under epic IDT-12219); IDT-18277, IDT-19366 (mail symptoms)

## Open questions for the user
- What did you recommend to the manager on 26/11 about the blocking test pipeline and the test design, and was it adopted?
- Did you raise the missing translation files with the developers?

# Serving the new Angular front next to the legacy PHP front (path-based routing)
Period: 2026-11-12 → 2026-12-01
Domains: containers, ci-cd, network, observability
Proposed role: led, implemented — the user's path-based proposal, approved by the manager on 12/11, within the manager's instruction to deploy Angular on the recette server after PHP 8 (see Context); the user chose path-based routing with their own written reasoning, one front per backend, the build location and the mail-template option; they wrote the trigger commit in the front repository; build/deploy code written with an AI agent

## Context
The company is replacing the legacy PHP pages page by page with an Angular front. The front had to be served on each recette instance so users can click from a PHP page to an Angular page and back, with one login.

Instruction from the manager (12/11): Angular must also be deployed on the new recette server ("oui, il faut"); after the user said it could not be done before the 16th: "finalise PHP8… et ensuite, on regarde Angular" [verified: Teams 12/11 with manager].

## Events
- 2026-11-12: the user framed the goal: "integrate in the current frontend ... and we replace the current php frontend with the angular frontend step by step", unsure between a separate host (FQDN) and a path [recalled: transcript 2026-11-12]
- 2026-11-12: the user's written analysis (French, for the team): path-based is better because of authentication cookies and CORS when moving from the PHP front to the Angular front; cleaner architecture with `/front/` → Angular container, `/v2/api/` → PHP-FPM, `/app/` → legacy web container; more coherent for replacing `/app` progressively [recalled: transcript 2026-11-12, pasted text]
- 2026-11-12: the user first proposed one shared front host name for PHP 7 and PHP 8; the manager wanted one host name per PHP version; after analysing the front repository the user proposed serving Angular by path on each instance host name (`/front/`); manager: "J'en pense que c'est très bien… beaucoup plus rapide" [verified: Teams 12/11 with manager]
- 2026-11-12: "je veux un /front pour php7 et un pour php8" and "i don't want it to work with both backend" → one front image per instance, built from the front branch matching its PHP code; no link from the new server to the old test environment [recalled: transcript 2026-11-12, memory note angular-front-decisions] [verified: f2b881d]
- 2026-11-12: front image built in the deployment repo, like the application image (user's decision) [recalled: memory note angular-front-decisions]
- 2026-11-13: build and deploy of the front of each instance at `/front/`; image tag per PHP version + commits; mail templates in a disk volume synced file by file by the front's start script (the user chose this "option 1" over a whole-set link switch, an image mount or HTTP) [verified: 447a2b9, ddecc70] [recalled: memory note angular-front-decisions]
- 2026-11-13: push trigger in the front repository, written and opened by the user [verified: front repo 1a23dd7a, PR #154/#155 merged 2026-11-16, IDT-17531]
- 2026-11-18: each front deployed to its own Bitbucket environment [verified: 63cff79, PR #19]
- 2026-11-23: the front's self-healthcheck produced 5,750 log lines a day, ~90 % of the recette log index; successful checks dropped at the agent [verified: 742dd0e, PR #26]
- 2026-12-01/02: after a developer merged the release branch into the PHP 8 front branch and the front image was rebuilt, PHP 8 QA failures fell from 18 to 3, the same 3 as on PHP 7 and the old environment [recalled: memory note php8-test-parity]

## Diagnosis and root cause
- The front reads the API address at build time; the developers' only relative build config pointed to the old path layout, so a build configuration matching the new layout was needed in the front repo [recalled: transcript 2026-11-13, memory note angular-front-decisions]

## What was done
- Traefik `PathPrefix(/front)` route per instance to an nginx container serving the Angular build
- Build/deploy pipelines per instance, cross-repo trigger, own deployment environment
- Mail templates shared with the PHP side through a synced volume
- Log noise removed at the agent

## Results and numbers
- Fronts live and auto-deployed on both instances from mid-November [verified: commits above]
- 5,750 log lines/day removed (~90 % of the index at the time) [verified: PR #26]
- QA failures on PHP 8: 18 → 3 after the front branch caught up [recalled: memory note php8-test-parity]

## Tools and technologies
Angular, nginx, Traefik path routing, Docker, Bitbucket Pipelines cross-repo triggers, Datadog agent log filters

## Decisions by the user
- 2026-11-12: path-based routing (their written reasons above), approved by the manager [verified: Teams 12/11 with manager]
- 2026-11-12: one front per backend — "i don't want it to work with both backend"
- 2026-11-12: build the front image in the deployment repo
- 2026-11-13: mail templates "option 1" (file-by-file sync)
- 2026-11-13: front build config — "we can use config=subdomain for build, php7 will trigger buy release candidate, and php8 will tiggerd buy php8 main" [recalled: transcript 2026-11-13]

## What the user refused or ruled out
- A separate host name for the front (two URLs for one application) [recalled: transcript 2026-11-12] — after first proposing a shared front host name themselves, then seeing the manager wanted one host name per PHP version [verified: Teams 12/11 with manager]
- One front serving both backends [recalled: transcript 2026-11-12]
- A front URL variable in the shared template (local instances do not matter) [recalled: memory note angular-front-decisions]

## Lessons / reusable patterns
- Strangler pattern for a front migration: same origin, path routing, shared session cookie, no CORS
- Build-time configuration in SPAs must match the routing layout of each environment
- Filter healthcheck access logs at the collector

## Evidence (private)
Deployment repo 447a2b9, ddecc70, f2b881d, 63cff79, 742dd0e; PR #19, #26; front repo 1a23dd7a (PR #154, #155); Jira IDT-17531 (child of IDT-16085)

## Open questions for the user
- Still open per memory: where to build the front long term, prefix-less config, the mail-templates folder variable — any update?

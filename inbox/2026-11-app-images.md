# Container images for a legacy PHP 7 / PHP 8.4 application
Period: 2026-11-02 → 2026-12-01
Domains: containers, ci-cd
Proposed role: led, implemented — the CTO's proposal of 29/10 (image and build in the deployment repo), decided and carried out by the user [recalled: user statement 2026-12-28]; the user wrote the PHP 7 image [recalled: user statement 2026-12-28]; the manager's Composer instruction stays in Context; the user moved the image into the deployment repo, wrote and merged the first image fixes themselves (session link), and reviewed and merged the others; Dockerfile changes mostly written with an AI agent

## Context
The main PHP application had a Dockerfile in its own repository, used only for development. For the new Docker servers the image had to be reproducible, pinned and built from either the PHP 7 release branch or the PHP 8.4 migration branch. In late October the CTO proposed that the image and its build live in the deployment repository.

Instruction from the manager (03–04/11): keep building with Composer dev dependencies ("poursuivre sans le --no-dev"); the user accepted but flagged the risk of dev dependencies in production [verified: Teams 03–04/11 with manager].

## Events
- 2026-10-29: CTO proposal: the application Dockerfile and build move into the deployment repo [recalled: memory note app-image-ownership]
- 2026-11-02: application image moved into the deployment repo [verified: 042157d, PR #1]
- 2026-11-03: the user created a PHP 8 ticket in Jira (IDT-16805) [verified: Teams 03/11]
- 2026-11-03/04: instruction from the manager to keep dev dependencies; the user accepted and flagged the production risk [verified: Teams 03–04/11 with manager]
- 2026-11-03: image moved to PHP 8.4, pinned to 8.4.27 on Debian 12; the application's composer.lock now honoured (it had been ignored: 45 of 94 root packages were newer than the lock); dev dependencies needed because the PHP 8.4 branch registers dev-only classes as services, so cache warmup failed without them; all 19 extensions checked [verified: 7ae1d53, a2c0f63, 6e0c48d, b923570, PR #7]
- 2026-11-04: login impossible on PHP 8.4: the code saves sessions in a folder that does not exist in the image; link to the sessions volume, which also keeps sessions across deployments [verified: 2722c65, PR #9, authored by the user]
- 2026-11-05: two images, PHP 7 and PHP 8, built and deployed side by side [verified: c3e866d]; the PHP 7 image written by the user [recalled: user statement 2026-12-28]
- 2026-11-26: Twig compiled cache moved out of the shared tmp volume into a tmpfs (see QA support topic) [verified: 8aa2d3d, PR #32]
- 2026-12-01: OPcache check on both instances: interned strings buffer full (16/16 MB and 12/12 MB); raised to 32 MB, rest unchanged; the user had asked about two earlier OPcache tickets, found to concern a cache shared by several tenants on the legacy servers, not this setup [verified: 0479205, PR #37] [recalled: transcript 2026-12-01]

## Diagnosis and root cause
- Dependency drift: composer.lock ignored in the build [verified: PR #7]
- Login failure: session path hard-coded in the framework config to a folder missing in the image [verified: PR #9]
- OPcache buffer full: PHP falls back to per-file string copies (memory, not recompilation) [verified: PR #37]

## What was done
- Pinned base images (exact PHP patch release), locked dependencies, extension check
- One image per PHP major, tagged with PHP version and both commits
- PHP settings in a shared ini per image, measured before changed

## Results and numbers
- Packages matching their lock: root 137/137, v2 236/236 after the fix [verified: PR #7]
- OPcache: 164/256 MB and 131/256 MB used, ~11,800 and ~12,900 cached files, 0 OOM restarts at the check [verified: PR #37]

## Tools and technologies
Docker, Debian 12, PHP-FPM 8.4 and 7.4, Composer, Symfony 7.4, OPcache, PECL extensions (ssh2, rar, imap)

## Decisions by the user
- 2026-11-02: application image and build in the deployment repository (the CTO's proposal of 29/10) [verified: 042157d, PR #1] — decided by the user [recalled: user statement 2026-12-28]
- 2026-11-05: PHP 7 image written by the user [recalled: user statement 2026-12-28]
- 2026-11-04: session link fix written and merged by the user [verified: PR #9 author]
- 2026-11-04: accepted the manager's instruction to keep dev dependencies, with the production risk stated in writing [verified: Teams 03–04/11 with manager]
- 2026-12-01: asked to check the OPcache tickets against the new setup [recalled: transcript 2026-12-01]

## What the user refused or ruled out
- Nothing recorded

## Lessons / reusable patterns
- Pin the exact runtime release and honour the lock file; check that installed packages match the lock
- Legacy code often hard-codes paths: links in the image are a cheap bridge until the code is fixed
- Measure OPcache status before tuning; change one setting

## Evidence (private)
Commits 042157d, 7ae1d53, a2c0f63, 6e0c48d, b923570, 2722c65, c3e866d, 8aa2d3d, 0479205; PR #1, #7, #9, #32, #37; Jira IDT-12219 (PHP 8 epic), IDT-16805 (PHP 8 ticket created by the user), IDT-15492, IDT-16657 (older OPcache tickets)
- Sources show the application had a development Dockerfile in its own repository and that the application image was moved from the code repo into the deployment repo (042157d, PR #1) — others may remember the image as the developers' Dockerfile; user states they wrote the PHP 7 image (statement 2026-12-28)

## Open questions for the user
- None

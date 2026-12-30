# Container images for a legacy PHP 7 / PHP 8.4 application
Period: 2026-11-02 → 2026-12-30
Domains: containers, ci-cd, security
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
- 2026-12-29: the PHP 8 build broke overnight with no change on our side: images are built from scratch (no cache) for each new application commit, and an extension installed without a version took the PECL release of the day (redis 6.4.0, which the pinned extension installer could not build) [verified: pipeline #381 log]. Redis pinned the same day [verified: PR #66]
- 2026-12-29: the user set the plan: "pin the version in the docker image, then verify the compatibility between these components, and then come up with a renovate solution" [recalled: transcript 2026-12-29]
- 2026-12-29: step 1: every PECL extension (amqp, apcu, brotli, imap, rar), Composer and the PHP 7 base image pinned to the exact versions the last green images ran, read from the build log; both images rebuilt from scratch, both instances deployed, smoke tests green [verified: 7bf3ca7, PR #67, pipeline #386]
- 2026-12-29: step 2 found already covered: `composer install` from a lock file checks the PHP version and every required extension against the image ("Verifying lock file contents can be installed on current platform"), so a separate check-platform-reqs step would only repeat it [verified: pipeline #386 log]
- 2026-12-29: the user asked to re-verify a first conclusion (that the PHP 7 code had no root lock file): the lock existed in the application repo since 2026-04; the PHP 7 Dockerfile copied only composer.json (a stale line from before the PHP 8 fix of 2026-11-03), so every PHP 7 build resolved its 151 root packages to the latest versions of the day: 43 differed from the lock, one by a major version, one tracking a moving dev branch [verified: application repo history, pipeline #386 log, 7ae1d53, c3e866d]. Fixed: the PHP 7 image installs from the lock (130 packages, no dev) [verified: b9df6d5, PR #68, pipelines #387 and #388]
- 2026-12-29: the user asked for the cost and gain of more multi-stage builds: the images were already multi-stage (Composer, git, Node and node_modules out of the final image); measured from registry layers: ~615 MB compressed per image, of which ~170 MB official PHP base and ~275 MB changing per deploy (code, libraries, front); more stages could only remove the ~99 MB of compilers in the official base by maintaining an own PHP base — little gain (base layers are pulled once) for a high, fragile cost → not done [verified: registry manifest of php8-d0d5899-7bf3ca7] [recalled: transcript 2026-12-29]
- 2026-12-29: dev dependencies out of the PHP 8 image, closing the production risk the user had flagged on 2026-11-04: the developers had excluded the dev-only classes from the service container on 2026-11-09; the user asked to check that before switching ("i think the dev already fix it"); proven locally on the current image (install --no-dev, cache warmup, container lint), then built by the pipeline and deployed: v2 libraries 359 MB → 279 MB, PHP 8 test instance smoke tests 27/27 [verified: application commit 8c64229 (IDT-14855), 4eafe00, PR #73, pipelines #398 and #399]
- 2026-12-29: side finding while checking the switch: three application files import PHPUnit names by mistake; in one, a Redis error handler catches only PHPUnit's exception type, so Redis errors are not handled; in another, an error path throws a PHPUnit class that does not exist in images without dev packages → documented in the pull request, reported to the developers (reminder 2027-01-18) [verified: application code at d0d5899, PR #73 description]

## Diagnosis and root cause
- Dependency drift: composer.lock ignored in the build [verified: PR #7]
- Login failure: session path hard-coded in the framework config to a folder missing in the image [verified: PR #9]
- OPcache buffer full: PHP falls back to per-file string copies (memory, not recompilation) [verified: PR #37]
- Overnight build break: unpinned PECL extensions + builds from scratch = the build changes by itself [verified: pipeline #381]
- PHP 7 drift: the fix of 2026-11-03 (honour the lock) reached the PHP 8 Dockerfile only; the PHP 7 one was written from the older text two days later [verified: 7ae1d53, c3e866d]

## What was done
- Pinned base images (exact PHP patch release), locked dependencies, extension check
- One image per PHP major, tagged with PHP version and both commits
- PHP settings in a shared ini per image, measured before changed
- Every version pinned (base images, PECL extensions, Composer, installer), each pin taken from the last green build
- Lock files honoured in both images; no dev dependencies in either image

## Results and numbers
- Packages matching their lock: root 137/137, v2 236/236 after the fix [verified: PR #7]
- OPcache: 164/256 MB and 131/256 MB used, ~11,800 and ~12,900 cached files, 0 OOM restarts at the check [verified: PR #37]
- PHP 7: 43 of 151 root packages had drifted from the lock; 0 after the fix [verified: pipeline #386 vs #387 logs]
- PHP 8 without dev packages: v2 libraries −80 MB (359 → 279 MB uncompressed) [verified: local test 2026-12-29, PR #73]
- Same day from break to fix: break (pipeline #381) → pins (PR #67) → lock fix (PR #68) → no-dev (PR #73), every step deployed with green smoke tests [verified: pipelines #386, #388, #399]

## Tools and technologies
Docker, Debian 12, PHP-FPM 8.4 and 7.4, Composer, Symfony 7.4, OPcache, PECL extensions (ssh2, rar, imap)

## Decisions by the user
- 2026-11-02: application image and build in the deployment repository (the CTO's proposal of 29/10) [verified: 042157d, PR #1] — decided by the user [recalled: user statement 2026-12-28]
- 2026-11-05: PHP 7 image written by the user [recalled: user statement 2026-12-28]
- 2026-11-04: session link fix written and merged by the user [verified: PR #9 author]
- 2026-11-04: accepted the manager's instruction to keep dev dependencies, with the production risk stated in writing [verified: Teams 03–04/11 with manager]
- 2026-12-01: asked to check the OPcache tickets against the new setup [recalled: transcript 2026-12-01]
- 2026-12-29: the three-step plan pin → compatibility → automated updates [recalled: transcript 2026-12-29]
- 2026-12-29: asked to re-verify two of the agent's conclusions (no lock file in PHP 7; dev classes still blocking --no-dev); both were wrong and corrected by the check [recalled: transcript 2026-12-29]
- 2026-12-29: dev dependencies removed from the PHP 8 image once the developers' fix was confirmed [verified: PR #73]

## What the user refused or ruled out
- 2026-12-29: more multi-stage splitting (own PHP base image) after the cost/gain measurement [recalled: transcript 2026-12-29]

## Lessons / reusable patterns
- Pin the exact runtime release and honour the lock file; check that installed packages match the lock
- Legacy code often hard-codes paths: links in the image are a cheap bridge until the code is fixed
- Measure OPcache status before tuning; change one setting
- A build from scratch with an unpinned dependency is a build that changes by itself: pin everything, take each pin from the last green build
- When a fix lands in one of two sibling files, check the other (the PHP 7 Dockerfile missed the lock fix for two months)
- Re-verify an agent's conclusion against the source before acting on it
- Measure image layers before restructuring a build: what changes per deploy matters more than total size

## Evidence (private)
Commits 042157d, 7ae1d53, a2c0f63, 6e0c48d, b923570, 2722c65, c3e866d, 8aa2d3d, 0479205, 7bf3ca7, b9df6d5, 4eafe00; PR #1, #7, #9, #32, #37, #66 (redis pin, not from the user's session), #67, #68, #73; pipelines #381, #386, #387, #388, #398, #399; application commit 8c64229 (IDT-14855, by a developer); Jira IDT-12219 (PHP 8 epic), IDT-16805 (PHP 8 ticket created by the user), IDT-15492, IDT-16657 (older OPcache tickets)
- Sources show the application had a development Dockerfile in its own repository and that the application image was moved from the code repo into the deployment repo (042157d, PR #1) — others may remember the image as the developers' Dockerfile; user states they wrote the PHP 7 image (statement 2026-12-28)

## Open questions for the user
- PR #66 (the redis pin on 2026-12-29) came from outside this session: was it you, or a colleague?

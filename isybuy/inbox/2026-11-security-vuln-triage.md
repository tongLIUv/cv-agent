# Vulnerability triage of a customer security report, image scanning and patching
Period: 2026-11-30 → 2026-12-17
Domains: security, ci-cd, containers, collaboration
Proposed role: led, implemented — scanning and image patches are infra work within the user's authority (role rule); the user owned the report for the customer answer (scope, format, DevOps viewpoint, browser tests, one ticket per vulnerability), asked for image scanning with a cost/gain view, and triggered the library and PHP patches; application fixes left to the developers; analysis and code done with an AI agent

## Context
A large construction customer sent a security scan report listing five vulnerable front-end libraries in the legacy PHP application. The company needed, for each finding: does it concern us, where, is it exploitable in our context, what to fix, with what priority. The new Docker images also had no vulnerability scanning.

## Events
- 2026-11-30: on the customer's security question, the user said they would review the CVEs and fix the Docker image, and that a developer is also needed [verified: Teams 30/11]
- 2026-11-30: the user asked (French) to check each vulnerability one by one in the main branch: does it concern us, where (links to our code), impacts, treat or not; then a report per flaw with potential impacts, possible correction and a DevOps viewpoint [recalled: transcript 2026-11-30]
- 2026-11-30: report written (French): 5 CVEs in DataTables 1.10.18, Moment.js 2.21.0 (×2), jQuery 2.2.3, Bootstrap 3.3.6; per CVE: exposure, attack scenario from the site, condition, target version and regression risks; exploitation data from CISA KEV and EPSS; one extra jQuery CVE not in the customer report noted as listed in CISA KEV (EPSS ~85 %); a public test page to remove from production [verified: Desktop rapport-vulnerabilites-…-2026-11-30.md]
- 2026-11-30: format corrections by the user: remove the out-of-report part; replace "what to remember" by "exploitation possibility" with official links only, "pas ton analyse"; simpler impact descriptions without how the flaw is built; "where" = just the library link in our repository [recalled: transcript 2026-11-30]
- 2026-11-30: the user asked for browser tests of the conditionally exploitable flaws on the PHP 7 test instance, then one Jira ticket per exploitable vulnerability (report section, current version, tests done), then tickets for the remaining ones in the same format [recalled: transcript 2026-11-30, memory] [verified: Jira keys IDT-21722, IDT-21723 recorded in notes]
- 2026-12-01: user: "can you intergrate trivy somewhere for the image scan or snyk somewhere for the dependances ? what's the costs and gain" → Trivy, report only, after every image build (OS, PHP vendor, JS lock file) and a nightly scan of the images running on the recette server, run on cloud runners; pinned release checked against its published checksum (a Trivy release had been replaced by a malicious one earlier in 2026) [recalled: transcript 2026-12-01] [verified: f070d49, 805131d, PR #39]
- 2026-12-11: the user asked to check the libssh2 version: 1.11.0 → build against 1.11.1 (strict key exchange, Terrapin CVE-2023-48795), used by the partner SFTP flows [recalled: transcript 2026-12-11] [verified: 4d57633, PR #47]
- 2026-12-17: after a press article on a critical PHP release, the user asked to patch: PHP 8.4.27 → 8.4.28 (14 fixes of 19 Nov) → 8.4.29 (critical release of 17 Dec, image bumped the same afternoon); "don't touch prod"; PHP 7.4 is end-of-life and cannot be patched [recalled: memory note php-security-patches] [verified: 7f12490, c769ab3, PR #51, merged 2026-12-17 as 41b2d42]

## Diagnosis and root cause
- Of 5 reported CVEs: one contextual false positive (a server-side Node.js flaw, library only used in the browser), one with the vulnerable code pattern present, others exploitable only under conditions not met today [verified: Desktop report]
- Image debt: PHP 7 image on an unsupported Debian release (1,213 fixable HIGH/CRITICAL OS findings) vs 228 on the PHP 8 image [verified: PR #39]

## What was done
- Per-CVE triage with context, priority (P1–P3) and fix target; browser tests on the test instance
- Jira tickets per vulnerability for developers
- Trivy report-only scanning in CI and nightly, no server install, no proxy dependency
- Library (libssh2) and runtime (PHP) patches through the normal image pipeline

## Results and numbers
- 5 CVEs triaged, 1 extra known-exploited CVE surfaced [verified: Desktop report]
- First scan: PHP 7 image 1,213 OS + ~70 library findings; PHP 8 image 228 + ~90; front base image 74; proxy image 26 + 59 [verified: PR #39]
- Scan cost: no licence, ~+400–700 pipeline minutes/month (vs ~1,450 used in 30 days); Trivy peak memory 250–320 MB [verified: PR #39]
- PHP patched within hours of the 17 Dec release image [recalled: memory note php-security-patches]

## Tools and technologies
Trivy, CVE/NVD, GitHub Security Advisories, CISA KEV, EPSS, Bitbucket Pipelines, Docker, libssh2, PHP 8.4, Jira

## Decisions by the user
- 2026-11-30: report structure and wording rules (quotes above); tickets per vulnerability
- 2026-11-30 or after: the answer to the customer sent by the user [recalled: user statement 2026-12-28 — all security work is the user's; no sending date or trace found]
- 2026-12-01: add scanning, judged on cost and gain (quote above)
- 2026-12-17: patch the recette images, "don't touch prod" [recalled: memory note php-security-patches]

## What the user refused or ruled out
- Own analysis in place of official sources in the exploitation section [recalled: transcript 2026-11-30]
- Findings outside the customer's report in the customer answer [recalled: transcript 2026-11-30]
- Patching production as part of this work [recalled: memory note php-security-patches]

## Lessons / reusable patterns
- Triage scanner output in context: exposure, attack path, condition, then priority
- Add exploitation likelihood (KEV, EPSS) with official links
- Start scanning in report-only mode to measure the debt before gating builds
- Pin and verify the checksum of security tools themselves

## Evidence (private)
Commits f070d49, 805131d, 4d57633, 7f12490, c769ab3; PR #39, #47, #51; Jira IDT-21722, IDT-21723 (and follow-ups); Desktop report file (2026-11-30)

## Open questions for the user
- How many Jira tickets were created in total, and were any fixes shipped by the developers?
- The out-of-report finding removed from the customer document: was it ticketed separately?
- Was the nightly scan schedule created in Bitbucket after the merge?

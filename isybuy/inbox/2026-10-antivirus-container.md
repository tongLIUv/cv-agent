# Antivirus scanning service (ClamAV) moved into a shared container
Period: 2026-10-22 → 2026-11-23
Domains: security, containers, observability
Proposed role: led, implemented — the user's written technical choice of 22/10 (one shared clamd container per machine), carried out in the deployment repository; decided by the user [recalled: user statement 2026-12-28]; the user asked for the analysis, chose the container option and set the alerting rule; implementation written with an AI agent

## Context
The application scans every uploaded file with ClamAV (clamd through a Unix socket, `clamdscan --fdpass`). If clamd is unreachable, every upload is refused. On the old servers clamd was installed directly on the machine (~1 GB RAM, ~250 MB of signatures). The Docker migration had to decide where clamd runs.

## Events
- 2026-10-22: first analysis (French): on the old test server clamd used 1.33 GB, the largest process on the machine, and the kernel killed it twice for lack of memory (two nights in September around 05:20); options compared: one clamd per platform (rejected: N × 1.3 GB), one shared clamd on a common Docker network with a REST API (rejected: every platform's PHP-FPM port, without authentication, would be reachable from the other platforms), one shared clamd through a socket in a volume (recommended: no common network, no API container, application config unchanged); also found that a missing client config file explained the failing uploads in the local stack and that a failed scan is reported to users as "infected" [verified: Desktop doc choix_technique_clamav.md, dated 2026-10-22]
- 2026-10-22: written technical choice: one clamd per machine, as a container, shared by every application container through a socket volume; compared with "installed on the machine" (resources equivalent; container = version and config in git, identical everywhere, carries over to Kubernetes); conditions: signature updates must reach the update servers, the machine's own clamd must be removed [verified: Desktop doc clamav-technical-choice.md, dated 2026-10-22]
- 2026-11-02: clamd added to the shared infrastructure template (with the reverse proxy and SFTP server) [verified: f421440, PR #1]
- 2026-11-04: the old machine-installed ClamAV removed during the legacy cleanup of the recette server [recalled: memory note recette-server-state]
- 2026-11-06: ClamAV in the deployment repo to follow the pattern of another internal project: signatures updated at start and every 2 hours, reloaded without restart; decided by the user [recalled: user statement 2026-12-28] [verified: Teams 06/11]. (This is the update schedule; the 2-hour *check* the user ruled out on 11-17 is a different thing.)
- 2026-11-06: user asked how a colleague's Kubernetes setup keeps clamd config and signatures fresh without filling the disk ("clamdv refuse to scan the files if the config is too old"), to reuse the idea for Docker [recalled: transcript 2026-11-06, other repo session]
- 2026-11-17: the clamd self-check log lines dropped at the Datadog agent [verified: 96f61ae, PR #16]
- 2026-11-17: user asked to check that signatures update as scheduled, and set the alert rule for stale signatures [recalled: transcript 2026-11-17]
- 2026-11-18: deploy-infra restarts clamd when its config file changed (compose does not recreate a container when only a mounted file changes) [verified: bc40e07, PR #19]
- 2026-11-23: monitor "Antivirus signatures not updated": no successful update for 2 days → alert (P3) [verified: PR #27]

## Diagnosis and root cause
- Config change not applied: clamd reads clamd.conf only at start; `docker compose up` recreates a container only when its definition changes, not when the content of a mounted file changes, so the running container kept the old file [verified: PR #19 description]

## What was done
- clamd runs as a pinned official image in the infrastructure stack, signatures in a volume, socket shared with the application containers [verified: Desktop doc; templates/infra]
- deploy-infra.sh compares the clamd.conf the container sees with the checkout and restarts clamd (no recreation) when they differ, then waits for health [verified: PR #19]
- Smoke test checks clamd with a clean file and the EICAR test file [verified: README "Test de fumée"]
- Log noise filter for self-checks; staleness monitor on signature updates [verified: 96f61ae, PR #27]

## Results and numbers
- Old machine install: ~980 MB RAM, ~249 MB signatures (measured 2026-10-21/22) [verified: Desktop doc]
- Staleness monitor: alerts after 2 days without a successful update [verified: PR #27]

## Tools and technologies
ClamAV (clamd, freshclam, clamdscan), Docker Compose, Datadog monitors (Terraform)

## Decisions by the user
- 2026-10-22: one shared clamd container per machine, reached through a socket volume (technical choice, status "Proposed") [verified: Desktop doc clamav-technical-choice.md] — decided by the user [recalled: user statement 2026-12-28]
- 2026-11-06: ClamAV follows another internal project's pattern (signatures updated at start and every 2 hours, reload without restart) [verified: Teams 06/11] — decided by the user [recalled: user statement 2026-12-28]
- 2026-11-17: signature alerting — user: "if it's not update in a day it's okay but if it's not update 3 days which means there is a problem"; then "Okay for the option A but i don't want the fause alert"; and no need for a check every 2 hours ("don't need every 2 hours") [recalled: transcript 2026-11-17]
- 2026-11-17: user asked to filter the clamd self-check logs ("for the clamAV can we filter the self check logs which is not useful ?") [recalled: transcript 2026-11-17]

## What the user refused or ruled out
- A very frequent signature check (every 2 hours) [recalled: transcript 2026-11-17]

## Lessons / reusable patterns
- A shared security daemon can run as one container per host and be reached through a socket volume, keeping its version and config in git
- Compose does not notice content changes in bind-mounted files: compare and restart explicitly at deploy time
- Alert on "no successful signature update for N days" rather than on every failed update, to avoid false alerts

## Evidence (private)
Commits f421440, 96f61ae, bc40e07; PR #1, #16, #19, #27; Desktop docs clamav-technical-choice.md and choix_technique/choix_technique_clamav.md

## Open questions for the user
- Was the "conditions to be confirmed by the infra team" step of the October choice done?
- The monitor uses 2 days; you mentioned 3 days as the real problem threshold: which one is final?

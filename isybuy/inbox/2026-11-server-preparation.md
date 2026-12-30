# Preparing a hardened, provider-managed Linux server for Docker
Period: 2026-10-22 → 2026-12-21
Domains: infrastructure, storage, security, documentation
Proposed role: led, implemented — server preparation was a milestone (5/11) of the user's plan approved by the manager on 28/10, done within the manager's Debian 12 instruction (02/11, see Context); the user ran every server operation (copy-paste over a session, no file transfer), took the cleanup and disk decisions and handled the provider requests; command blocks and runbooks drafted with an AI agent

## Context
The new test ("recette") server is a VM at a health-data-certified (HDS) hosting provider, Debian 12, 4 CPU / 8 GB RAM. The provider manages it with Puppet and security agents (EDR, log forwarder, auditd, fail2ban). No SSH file copy from the workstation: every file had to be pasted and checked by checksum. The server still carried the previous non-Docker installation. Goal stated by the user: Docker, Docker Compose and a Bitbucket runner on the machine. The manager described the recette server as "un vrai bac à sable pour toi" [verified: Teams 16/10 with manager].

Instruction from the manager (02/11): after the user asked to replace the server with a blank Debian 13, the manager refused: "on ne peut pas upgrader nous même et cela nous coute… nous allons devoir rester en Debian 12" [verified: Teams 02/11 with manager].

## Events
- 2026-10-22: the user asked for sudo on the recette server; the manager said to open a provider ticket; the manager re-sent the ticket on 28/10 and the user confirmed sudo access on 29/10 [verified: Teams 22/10, 28/10, 29/10 with manager]
- 2026-11-02: request to the provider listing the Docker blockers (net.ipv4.ip_forward = 0, kernel.modules_disabled = 1, list of modules to load at boot) and announcing the cleanup of the old stack (Varnish, nginx, PHP 7.4/8.2, ProFTPD, ClamAV, Supervisor, old application folder) while keeping the provider's tools [verified: provider ticket 02/11]
- 2026-11-02: the user asked to replace the server with a blank Debian 13; the manager said to stay on Debian 12 (see Context) [verified: Teams 02/11 with manager]. The same day, on the provider's Debian 13 offer, the user wrote "Votre proposition nous intéresse", asked lead time, cost, name/IP change, Docker prerequisites at install and disk space, and "En attendant, nous suspendons le nettoyage" [verified: provider ticket 02/11]. The order of these two exchanges is not clear from the sources
- 2026-11-03: legacy cleanup script prepared and dry-run: 69 packages of the old installation to purge (nginx, PHP 7.4/8.2, Varnish, ProFTPD, ClamAV, Supervisor) [recalled: transcript 2026-11-03 paste]
- 2026-11-04: cleanup applied with a backup; afterwards the leftovers unrelated to the provider (apache2, redis, nodejs) purged on the user's decision; provider tools checked still active [recalled: memory note recette-server-state]
- 2026-11-04: 32 unknown root files found across the system; analysed as EDR ransomware decoys (created one minute after an EDR config update, recreated by themselves after deletion); left in place, provider not contacted [recalled: memory note recette-server-state]
- 2026-11-04: Docker blocked: kernel module loading disabled by the provider's hardening (`kernel.modules_disabled=1`); the user sent a request to the provider [recalled: memory note recette-server-state]
- 2026-11-04: dedicated 50 GB logical volume for /var/lib/docker (the user chose to go straight to the dedicated-disk phase); Bitbucket runner 7.0.0 installed (shell runtime, own user, Java Temurin 25 from a tarball, secret kept out of the command line, systemd memory cap); test pipeline passed [recalled: memory note recette-server-state] [verified: 460b0a5 test pipeline, b66d167 runbook]
- 2026-11-04: the user told the manager that 5 tickets and 3 extra notes had been sent to the provider [verified: Teams 04/11 with manager]
- 2026-11-05: provider reboot; 14 kernel modules now loaded at boot; Docker Engine 29 + Compose installed from the official .deb files verified against the signed repository index (no apt source added, apt is Puppet-managed); second 50 GB LV for /var/lib/containerd because Docker 29 stores images there [recalled: memory note recette-server-state] [verified: e844612 Docker runbook, db9e2f2 check-host disk and module checks]
- 2026-11-05: prepare-server skill added (guided, one pasted block at a time) [verified: fc16d89, PR #12]
- 2026-11-06: permissions check of data folders; user asked to put it in check-host.sh "so that it's reproducible and traceble for the future servers" [recalled: transcript 2026-11-06] [verified: e6d4972 "check the deployment rights in check-host"]
- 2026-11-09: data folder set on the server's own 60 GB disk; Docker daemon pulls Docker Hub directly so the daemon proxy was dropped; checkout cloned with umask 022 because the root umask 027 made files unreadable to containers; day-one provider requests added to the runbook [verified: 7fa0e08, e6e33a8, 61f2aca, e600ded, PR #13]
- 2026-11-12: to the provider: "Sans retour de votre part concernant le serveur Debian 13, nous continuons à travailler sur notre serveur existant" [verified: provider ticket 12/11]
- 2026-11-19: reboot test added to the runbooks and skills [verified: 376af2d, PR #24]
- 2026-12-14..18: the same skill used to start preparing a third, bare machine (kernel request to the provider, connectivity checks) [recalled: memory note third-recette-server]
- 2026-12-15: on the third machine the provider's kernel change was done (14 modules loaded at boot, IP forwarding set in a separate sysctl file that wins over the hardening file) [recalled: memory note third-test-server]
- 2026-12-18: re-check of the recette server: the provider's configuration management had reverted their IP-forwarding edit; the running value came only from the Docker daemon at start; through the provider proxy some vendor hosts needed by the runner and Java downloads were blocked behind a re-signed "URL blocked" page while direct access worked [recalled: memory notes recette-server-state, third-test-server]
- 2026-12-17/21: runbook: a "request 0" (machine order) added; disks removed from provider requests after the user's correction [verified: PR #53 (open), 404ea6f, 04fdd3e] [recalled: memory note provider-scope]

## Diagnosis and root cause
- Docker would not start networking: module files were present but `modules_disabled=1` blocked loading; solved by the provider loading the needed modules at boot [recalled: memory note recette-server-state; transcript paste 2026-11-04]
- Images filling the wrong disk: Docker 29 uses the containerd image store, so images live in /var/lib/containerd, not /var/lib/docker → second LV [recalled: memory note recette-server-state]
- Settings edited by the provider can be reverted by its configuration management: re-check after a while, and know which component really sets a value (here the Docker daemon sets IP forwarding at start) [recalled: memory note recette-server-state]
- Containers unable to read checkout files: root umask 027 on the provider's servers → clone with umask 022 [verified: PR #13 description]

## What was done
- Cleanup of the legacy stack without touching provider-managed tools
- Disk layout with LVM (Docker, containerd, data), Docker installed from verified packages, runner as a systemd service with resource caps
- `check-host.sh` (CPU, RAM, swap, disks, kernel modules, deployment rights) and `setup-host.sh`; runbooks docs/docker-install.md, docs/bitbucket-runner.md, the provider configuration runbook; prepare-server skill
- A documented reboot test as the acceptance criterion of a server

## Results and numbers
- Server: 4 CPU, ~8 GB RAM, 2 × 50 GB LVs (Docker, containerd), 60 GB data disk [recalled: memory note recette-server-state]
- Runner ONLINE and test pipeline passed on 2026-11-04; Docker running on 2026-11-05 [recalled: memory note recette-server-state]
- 5 provider tickets and 3 extra notes in the first days (by 04/11) [verified: Teams 04/11 with manager]
- /var usage after cleanup ~480 MB [recalled: memory note recette-server-state]

## Tools and technologies
Debian 12, LVM, Docker Engine 29, Docker Compose, containerd, Bitbucket Pipelines self-hosted runner (Linux shell), Java Temurin, systemd, sysctl/kernel modules, Puppet-managed hosts

## Decisions by the user
- 2026-11-02: wrote the provider request (Docker kernel settings, cleanup plan keeping the provider's tools) [verified: provider ticket 02/11]
- 2026-11-02 → 12/11: every provider request of this topic (tickets of 02/11 and 12/11, the 04/11 requests) written and sent by the user [recalled: user statement 2026-12-28]
- 2026-11-02: suspended the cleanup while waiting for the provider's Debian 13 answer [verified: provider ticket 02/11]
- 2026-11-12: continue on the existing Debian 12 server (in line with the manager's instruction of 02/11) [verified: provider ticket 12/11]
- 2026-11-03: no VM snapshot needed for the test server, "but just be sure that we don't break the [provider] managed package" [recalled: transcript 2026-11-03]
- 2026-11-03: copy by paste only — user: "It's a HDS server, no ssh, so i can't copy from local to remote, just do it step by step for the copy" [recalled: transcript 2026-11-03]
- 2026-11-04: "every thing unrelated with [the provider] should all be deleted"; no backup needed for the leftover cleanup ("don't need back u[p]") [recalled: transcript 2026-11-04]
- 2026-11-04: "don't change any permission if not necessary" [recalled: transcript 2026-11-04, memory note server-minimal-changes]
- 2026-11-04: decoy files: no email to the provider since no action is needed from them [recalled: transcript 2026-11-04]
- 2026-11-04: "I'd like do directly phrase 2" (dedicated Docker disk now) [recalled: transcript 2026-11-04]
- 2026-11-05: keep Docker 29's default containerd image store and add a disk for it (no opt-out flag) [recalled: memory note recette-server-state]
- 2026-12-21: disks are not requested from the provider — user: "i don't need them create the volume, it's me who created it" [recalled: memory note provider-scope]

## What the user refused or ruled out
- Side fixes on the server during cleanup (e.g. changing a 777 folder) [recalled: memory note server-minimal-changes]
- Keeping one-off cleanup scripts in the repository [recalled: memory note local-one-off-scripts]
- Asking the provider to create disks [recalled: memory note provider-scope]

## Lessons / reusable patterns
- On provider-managed hosts, never add apt sources or run autoremove; install pinned packages verified against the signed index
- Check kernel module loading before installing Docker on hardened images
- Docker 29+ needs disk space under /var/lib/containerd, not only /var/lib/docker
- Encode every manual check into a re-runnable check script and a runbook; accept a server only after a reboot test
- Keep provider requests to what only the provider can do (kernel, network)
- Behind a TLS-inspecting proxy, check the certificate issuer and the body of a 403 before concluding a host is reachable

## Evidence (private)
Commits 460b0a5, b66d167, e844612, db9e2f2, fc16d89, 7fa0e08, 61f2aca, e6d4972, e600ded, 376af2d, 404ea6f, 04fdd3e; PR #10, #12, #13, #24, #53; provider tickets 02/11 and 12/11; Teams with manager 16/10, 22/10–29/10, 02/11, 04/11

## Open questions for the user
- Exact time spent on the server preparation (days)?
- Debian 13: on 02/11 you told the provider their offer was of interest and suspended the cleanup, and the same day the manager said to stay on Debian 12; the cleanup was then applied on 04/11. In which order did this happen, and what made you resume the cleanup?
- Dates: the provider request of 02/11 already listed the Docker kernel blockers, while the memory note places the request on 04/11. Was the 04/11 request a follow-up?
- Was the decoy-file analysis shared with anyone (security team)?

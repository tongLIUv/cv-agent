# New production server: network and settings requests, read-only inventory of the current server, and a production web-server fix
Period: 2026-11-06 → 2026-12-16
Domains: infrastructure, storage, network, documentation
Proposed role: led, implemented — the inventory and the production fix are the user's infra work (role rule); the user wrote the request texts for the new production server (network flows, Docker and kernel settings) and ordered the machine [recalled: user statement 2026-12-28] (a source crediting the manager with the provider tickets is kept under "Evidence (private)"); the user ran every read-only block on production (gentle on resources), and on 2026-12-16 fixed production themselves after an automated update left front pages unserved; analysis with an AI agent

## Context
Production runs on one large legacy server hosting several platforms (product production, pre-production, hotfix, sandbox, demo, training). A new production server, prepared like the recette one, was ordered from the hosting provider. Before migrating, the team needed an exact picture of the current server without disturbing it.

Instruction / decision from the manager (06/11): the new production server will use the current production database server [verified: Teams 06/11 with manager].

## Events
- 2026-11-06: the user sent the manager the request texts for the new production server: Docker and kernel settings; outbound allow-list for the Bitbucket runner, Docker Hub, ClamAV signature updates and the application's external APIs; a DNS / load-balancer request to follow [verified: email 06/11]
- 2026-11-06: the manager decided that the new server reuses the current production database server [verified: Teams 06/11 with manager]
- 2026-11-24: the user listed the production platforms; plan: inventory by read-only blocks pasted by the user (nice/ionice, timeouts), area by area, no secrets collected (setting names only); blocks kept local [recalled: memory note prod-inventory]
- 2026-11-24: block 1 results: Debian 10, 16 CPU, 62 GiB RAM (load 5–6), 4 TB data disk 81 % used, 1.7 TB storage 75 %; 9 platform folders; services: nginx, PHP-FPM 7.4 only, ProFTPD, local Redis, supervisor, postfix, ClamAV, Datadog agent, cron; no local PostgreSQL/RabbitMQ [recalled: memory note prod-inventory]
- 2026-11-24: finding: the legacy layer picks its platform file from the folder name while the new images pick it from a variable → that variable must become the folder name on the new server (affects SFTP login suffixes, cookies and monitoring) [recalled: memory note prod-inventory]
- By 2026-11-26: the user ordered the new production machine [recalled: memory note prod-inventory] [recalled: user statement 2026-12-28]
- 2026-12-15/17: SFTP part of the inventory (88 accounts, hash formats, host keys, ~173k sessions of logs) — see partner SFTP topic [recalled: memory note sftp-user-migration]
- 2026-12-16: hotfix and sandbox Angular front pages returned 404 on production: an automated update of the server-scripts repository (2026-12-14) had added an nginx include whose files were never linked into /etc/nginx, so `nginx -t` failed and no reload happened; earlier hand edits had also been stashed by the update script [recalled: memory note prod-inventory]
- 2026-12-16: fix by the user on production: backup, copy of the missing snippet and rate-limit config, `nginx -t`, reload; fronts back to 200 [recalled: memory note prod-inventory]

## Diagnosis and root cause
- Front 404: configuration referenced files not installed by the update procedure, and the update script neither tested nor reloaded nginx, so the running nginx kept an old config while the files on disk were broken; a restart would have taken every platform down [recalled: memory note prod-inventory]

## What was done
- Request texts for the new production server, reusing what the recette server had needed (kernel settings for Docker, outbound flows)
- Low-impact inventory method for a production server shared by many platforms
- Production nginx repaired with backup and syntax test before reload
- Gaps reported to the owners of the server-scripts repository (update script without test/reload, hand edits lost)

## Results and numbers
- Inventory baseline: 16 CPU, 62 GiB RAM, 4 TB at 81 %, 9 platforms, 105 + 39 FTP folders [recalled: memory note prod-inventory]
- Fronts restored on 2026-12-16 before any restart could take all platforms down [recalled: memory note prod-inventory]

## Tools and technologies
Debian, nginx, PHP-FPM, ProFTPD, Redis, supervisor, postfix, ClamAV, shell (read-only checks with nice/ionice), Git

## Decisions by the user
- 2026-11-06: list of network flows and host settings to request for the new production server [verified: email 06/11]
- 2026-11-24: inventory by read-only blocks, gentle on production [recalled: memory note prod-inventory]
- By 2026-11-26: order of the new production machine [recalled: user statement 2026-12-28]
- 2026-12-16: fix production nginx themselves, with backup and test [recalled: memory note prod-inventory]

## What the user refused or ruled out
- Collecting secrets during the inventory [recalled: memory note prod-inventory]
- Committing the one-off inventory scripts [recalled: memory note local-one-off-scripts]

## Lessons / reusable patterns
- Inventory production with read-only, low-priority, time-bounded commands, area by area
- After any config deployment: `nginx -t` then reload, in the script, not by memory
- A server that "works" may run on a config that would fail at the next restart: test the on-disk config

## Evidence (private)
No commits (read-only work and a manual fix). Email to the manager 06/11 (new production server requests); Teams with manager 06/11. Related tickets owned by others: IDT-21754 (API rate limit), IDT-16149 (front blocks)
- Source credits the manager — user states they ordered the machine (statement 2026-12-28): Teams 06/11 with manager, the manager created the tickets with the hosting provider's service delivery manager [verified: Teams 06/11 with manager]

## Open questions for the user
- Was the inventory completed (cron/workers, external services, network areas) and summarised for the migration?
- How did you detect the front 404 on 2026-12-16 (report from a user, monitoring, yourself)?
- Delivery date of the new production server?

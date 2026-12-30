# End-to-end smoke test after each deployment, and the reboot incident that added a reboot test
Period: 2026-11-02 → 2026-11-26
Domains: ci-cd, containers, infrastructure, documentation
Proposed role: led, implemented — the user's fix, approved by the manager on 19/11 ("Tu peux y aller, c'est ton serveur"), within the manager's requirement that service comes back by itself after a reboot (see Context); the user ran the tests on the server, handled the 2026-11-19 outage, challenged the fix until it was clear, opened and merged the fix PR, and made the reboot test part of server acceptance; scripts written with an AI agent

## Context
Each deployment of an instance needed proof that every flow works with the real configuration and secrets, not only that containers start. On 2026-11-19 a server reboot (the hosting provider's patch reboot) showed a second gap: containers that deploy fine may not come back after a reboot. The manager's requirement, stated that day: "retour du service en auto dans le cas d'un reboot… essentiel" [verified: Teams 19/11 with manager].

## Events
- 2026-11-02: smoke test script added with the deployment scripts; run by the pipeline after each instance deployment, a broken flow fails the deployment [verified: b862f1a; README "Test de fumée"]
- 2026-11-05..12: waits for the first cron jobs; SFTP round trip with a temporary partner account; legacy FTP folder link checked; reads the instance's own values [verified: eefe7d0, 29d8a92, 96e149d, 9b970a4]
- 2026-11-16: all HTTP checks failed right after deployments because Traefik answers 404 for a few seconds for a new container; the check now waits up to 30 s for the route; Mercure checked the two ways the application subscribes (anonymous and with a token) [verified: 74cd62b, 832afaf, PR #15]
- 2026-11-19: the reboot was the hosting provider's patch reboot; the PHP containers did not restart while the other containers came back through systemd; the manager gave the go-ahead for the fix: "Tu peux y aller, c'est ton serveur"; the user reported afterwards "La solution a bien marché" [verified: Teams 19/11 with manager]
- 2026-11-19: after the reboot of the recette server, every instance container stayed down: Docker cannot restart a container that mounts an image with a subpath after a reboot (upstream issue moby #50999, open) [verified: PR #23 description; README "Test de redémarrage"]
- 2026-11-19: the user first wanted to keep the image-mount design — "I still want to use the solution using image to mount the config" — asked to check the Docker docs and found an external post-mortem confirming no fix; refused to depend on the deployment history file — "i don't want to depends on deployed.txt"; asked the risks of the volume option — "If we use the B solution, what's the risk ? is it possible that too much volume will be created because one folder per verison ? what about the prevouis version ? ... is it possible that the running config is the old code ?"; after a step-by-step explanation: "okay it's clear, you can commit" [recalled: transcript 2026-11-19]
- 2026-11-19: fix merged: the deployment copies the instance configuration from the config image into a volume, one folder per content version (never changed once written), old folders removed after 30 days [verified: a8c85ad, 1642df6, PR #23, opened and merged by the user]
- 2026-11-23: reboot test added to the runbooks and skills, with the rule "no image mounts in long-running containers" [verified: 376af2d, PR #24, authored by the user]
- 2026-11-23: the user traced new alerts to the same patch reboot, which had restarted supervisord tasks on another server, plus a crash-looping test-flows process; the manager stopped the supervisord tasks by hand [verified: Teams 23/11 with manager]
- 2026-11-23: user: "make sure that the reboot doesn't start every deployment" [recalled: transcript 2026-11-23]
- 2026-11-26: smoke test also checks that the Twig cache is a tmpfs [verified: 77b322b, PR #32]

## Diagnosis and root cause
- Reboot outage: image mounts with subpath are not restored by the Docker daemon at boot (moby #50999); containers exit with an error naming the missing mount [verified: PR #23; README]
- Post-deploy false failures: Traefik route discovery delay [verified: PR #15]

## What was done
- 25-check smoke test: containers; HTTP chain Traefik → nginx → PHP-FPM, static files, API, unknown host, public URL; configuration mounted in 4 containers, nginx -t, JWT keys; PostgreSQL, Redis, RabbitMQ round trip, worker connections, Mercure publish→subscribe; antivirus (clean file + EICAR); SMTP; SFTP partner round trip; shared folders; cron. It leaves nothing behind [verified: README "Test de fumée"]
- Config delivery changed from image mount to versioned folders in a volume
- Reboot test procedure: reboot, then without restarting anything, every permanent container must be Up since boot and only one-shot containers exited with 0 [verified: README "Test de redémarrage"]

## Results and numbers
- 25 checks per deployment [verified: README]
- Outage of 2026-11-19: all recette instances down until redeployed (duration not recorded) [verified: README]
- Planned reboot test: 2–3 minutes of downtime [verified: README]

## Tools and technologies
Shell, Docker Compose, Traefik, nginx, PHP-FPM, PostgreSQL, Redis, RabbitMQ, Mercure, ClamAV (EICAR), SMTP/mail catcher, SFTPGo API, phpseclib3, Bitbucket Pipelines

## Decisions by the user
- 2026-11-19: no dependency on the deployment history file; volume option accepted after a risk review (quotes above) [recalled: transcript 2026-11-19]; fix applied on the server with the manager's go-ahead [verified: Teams 19/11 with manager]
- 2026-11-19: asked for a short summary to report to the manager, and "comment éviter que ça arrive la fois prochaine ?" (how to avoid it next time) [recalled: transcript 2026-11-19]
- 2026-11-23: a reboot must not trigger every deployment (quote above) [recalled: transcript 2026-11-23]

## What the user refused or ruled out
- Making the config depend on the deployment history file [recalled: transcript 2026-11-19]

## Lessons / reusable patterns
- A smoke test proves a deployment; only a reboot test proves a server. Make both acceptance criteria
- Test flows end to end with real secrets, and clean up after the test
- Avoid image mounts (subpath) in long-running containers until moby #50999 is fixed; copy into a volume with content-addressed folders instead
- Retry route checks after a deploy instead of failing on discovery delay

## Evidence (private)
Commits b862f1a, eefe7d0, 29d8a92, 96e149d, 9b970a4, 74cd62b, 832afaf, a8c85ad, 1642df6, 376af2d, 77b322b; PR #15, #23, #24, #32; Jira IDT-17589; upstream moby #50999; Teams with manager 19/11, 23/11

## Open questions for the user
- How long were the instances down on 2026-11-19, and who noticed first?
- Has the reboot test been run again since the fix, with what result?

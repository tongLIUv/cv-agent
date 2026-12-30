# Deployment-as-code repository for a legacy PHP platform moving to Docker
Period: 2026-10-14 → 2026-12-17
Domains: containers, ci-cd, documentation, collaboration
Proposed role: led, implemented — work done within the manager's instruction of 16/10 (dedicated repository, see Context: the idea of the repository is the manager's, not the user's) and the user's migration plan approved by the manager on 28/10; the user set the structuring rules (one template + one override place, what is shared, no extra layers) and the repository split, and built the repository with an AI coding agent. The manager had tested a first deployment system before (07/10)

## Context
iSYBUY ran its main PHP application (legacy PHP layer + Symfony "v2" API) on servers configured by scripts and hand edits. An epic (IDT-16085, "deploy the test environment with Docker"), created by the user on 2026-10-16 [verified: Teams 16/10], aimed to move it to Docker. On 2026-10-07 the manager had shared the documentation of a new deployment system he had tested on a recette environment [verified: Teams 07/10 with manager].

Instruction from the manager (16/10): the user had proposed to work from the application repository on their own branch and pipeline; the manager suggested "travailler depuis un nouveau repo dédié et sur les repo existant uniquement modifier la pipeline pour générer les images automatiquement"; the user agreed: "Oui je suis d'accord avec toi pour avoir un archi clean" — this is the origin of the deployment repository [verified: Teams 16/10 with manager]. In October the user studied how to organise the repositories and the deployment workflow; on 2026-10-22 a new deployment repository was created and became the single place describing how every server and instance runs.

## Events
- 2026-10-14: Jira drafts of the epic already set the principles later kept: configuration never inside the application image ("Un changement de config ne déclenche jamais de rebuild"), two repositories with two versions and two pipelines, the (code version, config version) pair recorded on every deployment in an append-only history and as container labels, rollback = redeploy the previous commit, migrations never rolled back; open decision: reuse the existing scripts repository or create a dedicated one [verified: OneDrive doc 14/10]
- 2026-10-20: the user's written analysis of the deployment workflow: a "deployment record" per operation (image digests, code commit, config commit, trigger, result), code-only / config-only / rollback scenarios, nothing typed by hand [verified: Desktop doc DEPLOY-WORKFLOW.md, dated 2026-10-20] [recalled: user statement 2026-12-28 — written by the user]
- 2026-10-20: the user's written proposal for the repository split and developer workflow (IDT-16140): code repo owns what depends on the code version, an infrastructure repo owns what depends on the environment; the only link is the published image; rules for who may change what; a new variable is added in advance and removed only after the code no longer needs it [verified: Desktop doc IDT-16140-resume.md, dated 2026-10-20] [recalled: user statement 2026-12-28 — written by the user]
- 2026-10-20: the user's technical choice "serve the code without a shared volume": a named volume shared by PHP and nginx kept serving old code after an image update (9 risks listed, several observed on the local stack) [verified: Desktop doc choix_technique_deux_containers.md, dated 2026-10-20] [recalled: user statement 2026-12-28 — written and decided by the user]
- 2026-10-16: the user created the migration epic; dedicated repository agreed with the manager (manager's proposal, see Context) [verified: Teams 16/10 with manager]
- 2026-10-21: Docker Compose stack running locally; the user noted that images and configuration were not all in git and that Redis, Mercure and RabbitMQ were installed directly on the old test server [verified: Teams group chat 21/10]
- 2026-10-28: the user proposed Docker 29 image mounts as another way to give the web server the code without a shared volume, and offered to test it [verified: Teams 28/10 with manager]
- 2026-10-29: local note of a discussion on technical choices: repositories (infrastructure and code), repository organisation and workflow, antivirus deployment, HTTP cache, session storage, configuration vs code workflow, maintenance principles (outcome not written) [verified: local note 29/10]
- 2026-10-22: repository created; first commits: README, database scripts (deploy-databases.sh, reset-db.sql) [verified: eccc128, 32914eb, d392b2a, 3ee0a15, 6255b61]
- 2026-10-29: the CTO proposed moving the application Dockerfile and its build from the code repo into the deployment repo, to isolate developers' work from deployment; the user postponed the discussion to a dedicated session; analysis of the risks and of an explicit "image contract" checked at build time [recalled: memory note app-image-ownership]
- 2026-10-30: the user rejected a 3-level override chain (template → server → instance) and a "mirror" mechanism as too hard to follow; rule set: each file has a template and exactly ONE override place [recalled: memory note config-layer-model]
- 2026-11-02: first full structure pushed: compose templates for infrastructure and instance, a configuration image built from per-instance values/ folders, deployment scripts, the application image moved from the code repo, a local "server" with stand-ins for external services, Bitbucket pipelines [verified: PR #1, f761071..060c4cd]
- 2026-11-02: the user asked for small topical commits, never one big commit, and approval before each commit [recalled: memory note commit-policy]
- 2026-11-19: the configuration image is no longer mounted into running containers but copied into a volume at each deployment (one folder per content version) after a reboot incident [verified: PR #23, a8c85ad] (see topic "reboot incident")
- 2026-12-17: deployment history rewritten: one file per instance, one block per deployment listing app, config and front with code commit, image tag and image id, pipeline number or "by hand" [verified: PR #52, ed9ac5b]

## What was done
- Repository layout: `templates/` (shared by every server/instance), `servers/<server>/` (only what differs), `scripts/`, `images/`, `docs/` [verified: README "Organisation"]
- Two rules written into the README: (1) one template and one single place to modify it (server level for infrastructure, instance level for instance compose and values); (2) a file reaches the server either through the configuration image (anything in a values/ folder, small, no secret) or through the fixed checkout of the repository at the deployed commit [verified: README "Deux règles"]
- Value semantics: template values are shared by all instances, an instance can override a key or add its own, a template change applies everywhere; values that differ per instance are never put in the template; deploy fails if a mandatory value is missing [verified: README "Valeurs"]
- Images named after the commits they contain; a published image is never replaced; a pipeline with no change finds its image and builds nothing [verified: README]
- Compatibility rule: main must work with every application/config version still deployed (rollback = old image + current main); to add something, publish the image first, then change compose; to remove, the reverse [verified: README]
- Secrets never in git nor carried by the pipeline: placed by hand on each server at a fixed path outside the checkout; committed `secrets.env.example` files list keys with placeholders; scripts refuse a file that still has a placeholder; check.sh fails if a secret file or key is tracked [verified: README "Secrets"]
- Infrastructure and instances deployed separately (two scripts, two Docker projects), both idempotent [verified: README]

## Results and numbers
- One repository describes 2 servers (recette and a developer workstation) with the same structure; adding an instance = a values folder + secrets (documented runbook and skill) [verified: README, docs/instance-deploy.md]
- Every instance deployment records three versions: application image, configuration image, repository commit [verified: README]

## Tools and technologies
Docker Compose (template + override merge), Bitbucket Pipelines, Bitbucket Packages (registry), shell scripts, Git

## Decisions by the user
- 2026-10-20: repository split and developer workflow (IDT-16140: the code repository owns what depends on the code version, the infrastructure repository what depends on the environment, the published image is the only link) [verified: Desktop doc IDT-16140-resume.md] — decided by the user [recalled: user statement 2026-12-28]
- 2026-10-20: serve the code without a shared volume [verified: Desktop doc choix_technique_deux_containers.md] — decided by the user [recalled: user statement 2026-12-28]
- 2026-11-02: application Dockerfile and build moved into the deployment repository (the idea was the CTO's proposal of 29/10) — decided by the user [recalled: user statement 2026-12-28]
- 2026-10-30: one template + exactly one override place; template holds only what is truly identical for every instance — user: "very difficult to understand the override behavior" (about the 3-level chain) [recalled: memory note config-layer-model]
- 2026-10-30: value semantics in the user's words: template values shared by ALL instances; an instance can modify a template value or add a new key without touching the template [recalled: memory note config-layer-model]
- 2026-11-02: clean history, small topical commits, ask before every commit [recalled: memory note commit-policy]
- 2026-11-04: one-off server scripts stay local, never in the repository — user: "no this script is only local" [recalled: transcript 2026-11-04, memory note local-one-off-scripts]
- 2026-11-19: user did not want the design to depend on the deployment history file — user: "i don't want to depends on deployed.txt" [recalled: transcript 2026-11-19]
- 2026-11-25: user wanted developers to see which code commit and which config commit are deployed — user: "What i want to that the devleopper can check the commit of the [code repo] and also [deployment repo]" (led later to the per-instance history, PR #52) [recalled: transcript 2026-11-25]

## What the user refused or ruled out
- 3-level override chains and a server-level values layer; a mirror between servers [recalled: memory note config-layer-model]
- Locking in answers to open design questions (multi-server split for a large customer, production URL mode, worker transports) before they are decided [recalled: memory note open-deployment-decisions]

## Lessons / reusable patterns
- "Template + one override place" keeps configuration readable; anything identical everywhere goes up into the template, anything per instance stays in the instance
- Ship configuration as a small immutable image named after its commit: config changes become releases, without rebuilding the application image
- Write a compatibility rule for rollback: the current deployment code must accept every version still deployed
- Keep secrets out of git and out of the pipeline; commit only placeholder lists and make scripts refuse placeholders

## Evidence (private)
PR #1, #23, #52; commits eccc128, 6255b61, f761071, f421440, 5395afb, 042157d, a8c85ad, ed9ac5b; Jira IDT-16085, IDT-16140; OneDrive jira-epic-testci-docker.md (14/10); Desktop docs DEPLOY-WORKFLOW.md, IDT-16140-resume.md, choix_technique/choix_technique_deux_containers.md

## Open questions for the user
- Were the 14/10 Jira drafts (epic and 9 tickets) reviewed with anyone before the epic was created on 16/10?
- The October analyses (DEPLOY-WORKFLOW, IDT-16140 résumé, shared-volume choice) are yours: were they presented to or approved by anyone?
- Are the manager (dedicated repository and image builds in the existing pipelines, 16/10) and the CTO (Dockerfile and build in the deployment repo, 29/10) the same person? Needed to word the Context correctly.

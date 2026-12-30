# Onboarding, roadmap and the plan for moving the test environment to Docker
Period: 2026-10-05 → 2026-11-12
Domains: collaboration, containers, infrastructure
Proposed role: led, implemented — the user's plan, approved by the manager on 28/10 ("ils sont bien, je te laisse avancer") and carried out by the user (both test instances live on 12/11). The user proposed their own roadmap order before their return, wrote the Jira drafts of the migration epic and its tickets, created the epic, wrote the migration plan (milestones, decision points, fallback, scope limits), had it approved by the manager and split the external requests with the manager [verified: Teams with manager 05/10–28/10, OneDrive doc 14/10, email 28/10]

## Context
The user started work on 2026-10-06, back in France one day late because of a travel delay [verified: Teams 05/10 with manager]. Before that the user had sent the manager a modified roadmap whose part 3, "Ordre proposé", "définit mon plan d'action à mon retour" (sent 31/08, discussed 05/10) [verified: Teams 31/08 and 05/10 with manager]. A local file saved on 06/10, "Plan d'action — Audit technique & migration Docker", gives a position on the 10 priorities of a technical audit (secrets, CI/CD guard-rails, vulnerabilities, backups, database monitoring, tests, knowledge sharing…) and a 3-month order of work; it is probably that roadmap (not confirmed) [verified: local file, 06/10]. The test ("recette") environment ran on servers configured by scripts and hand edits; the hosting provider's access tools and the release process had to be learned first.

Instruction from the manager (12/10): "par quoi penses-tu commencer et quand ? je vais avoir besoin de visibilité de ta part sur ce que l'on va mener côté devops" [verified: Teams 12/10 with manager].
Instruction from the manager (06/10): a recurring 30-minute one-to-one, with the agenda set by the user — "c'est toi qui fixes l'ordre du jour" [verified: calendar, invite accepted 06/10].

## Events
- 2026-10-05: the user asked the manager for feedback on their modified roadmap (part 3 "Ordre proposé" = their action plan) [verified: Teams 05/10 with manager]
- 2026-10-06: roadmap file "Plan d'action — Audit technique & migration Docker": October local Docker image → Oct–Nov first deployment and stability test on a non-customer server → November CI/CD → Nov–Dec CI/CD guard-rails (remove ignored failures, secret scanning in observation mode, image vulnerability scan) → December secrets (a full month: strategy, rotation, Git history purge) → January migration preparation → from February the first production estate, then the second customer's estate, long term a managed Kubernetes target with a cost-per-customer goal. Key phrases: "La migration Docker ne doit pas être présentée comme une solution aux 10 priorités"; never migrate both production estates at the same time [verified: local file, 06/10] — written by the user, including the "our position" column on the audit priorities [recalled: user statement 2026-12-28]
- 2026-10-07: the manager shared the documentation of a new deployment system he had tested on a recette environment [verified: Teams 07/10 with manager]
- 2026-10-07: the user installed the hosting provider's access tools; the remote connection tool did not work yet [verified: Teams 07/10 with manager]
- 2026-10-08: on mobile app delivery the user said it "peut être automatisé comme ce qu'on a fait pour le app web" and "Si on l'automatise, on a plus besoin de la presta non ?" (opinion, no decision) [verified: Teams 08/10]
- 2026-10-08: helped a developer debug a routing problem (API docs working, legacy pages not), pointing to the web proxy logs [verified: Teams group chat 08/10]
- 2026-10-08..16: release and Git workflow discovery: the user asked a senior developer and a team channel about release tags, the release-candidate and hotfix-candidate branches, the 5 a.m. nightly merge and the evening production releases (questions, no decisions) [verified: Teams chats 08/10–16/10]
- 2026-10-09: offered to restrict the mobile app's cloud API keys after an external audit of the Android repository; no follow-up found [verified: Teams channel 09/10]
- 2026-10-09: the user asked a QA/dev colleague for a database dump to test Docker locally [verified: Teams 09/10]
- 2026-10-12: the user answered the manager: Docker started the week before and running locally, a database dump needed, all URLs listed from the repositories' scripts; the user built a page listing every platform and its URLs; the manager pointed to the lightest reference dump and proposed to look at the hosting provider together — the user organised that meeting the same afternoon [verified: Teams 12/10 with manager, OneDrive file 12/10, Sent Items 12/10]
- 2026-10-12: in the mobile team channel the user asked to agree on a version naming convention and on what a release tag means before writing a branch policy, and proposed their usual flow (feature branches → test branch → pipeline build and QA → Git tag on the validated commit → patch versions); the external developer then proposed CI builds triggered by release tags "now that we have DevOps on the project"; no answer from the user found [verified: Teams channel 12/10]
- 2026-10-14: the user wrote the Jira drafts for the epic "deploy the test instance on the recette server with Docker" and 9 child tickets (registry access, validation of the outbound flows and of the CI runner under the health-data hosting rules, server preparation, DNS and TLS, application images, build and push in CI, server-side deploy scripts with a lock, health check and append-only deployment history, instance configuration and routing, deployment through the runner) with blocking links, 7 open decisions and a definition of done [verified: OneDrive doc 14/10]
- 2026-10-15: asked the developers what bothered them on the infrastructure side and in the local Docker set-up, "j'aimerais bien savoir les avis de devs"; on configuration drift: "c'est la fiabilité de infra qui compte"; on logs: "il y a plus de travail du coté dev que infra" [verified: Teams 15/10 with a senior developer]
- 2026-10-16: the user created the epic for the migration of the test environment to Docker (IDT-16085) with its technical tickets and offered to follow their proposed plan if the manager agreed with its direction; dedicated deployment repository agreed with the manager (see deployment-repo-design) [verified: Teams 16/10 with manager]
- 2026-10-21: the user proposed moving the cache, message broker and real-time hub, installed directly on the old test server, to containers with newer versions, "car certains versions de ces stacks seront plus maintenues", compatibility with the application to check [verified: Teams group chat 21/10]
- 2026-10-22: the user needed sudo on the new recette server ("/var est presque plein", Docker daemon settings to check); not in sudoers; the manager said to ask the hosting provider and the user opened the request; granted on 29/10 after the manager re-sent it [verified: Teams 22/10–29/10 with manager, provider notifications]
- 2026-10-22: asked how sessions are stored (legacy layer in files, API in the cache server, per a senior developer) to prepare the container design [verified: Teams 22/10]
- 2026-10-28: the user emailed the manager the plan: a new test instance on the recette server under Docker Compose, the old test instance on the other server kept in place; milestones 3/11 local tests (study a configuration image instead of mounted files), 5/11 prepare the server, 10/11 CI build and deployment strategy, 16/11 deploy, 17–18/11 margin, 19/11 demo; two database options (shared recette database server vs a PostgreSQL container on the new server) to decide at the 10/11 one-to-one; access to the managed services needed before 16/11, otherwise run those services in containers; out of scope: functional tests and copying existing documents [verified: email 28/10]
- 2026-10-28: the user proposed Docker 29 image mounts to give the web server the code without a shared volume ("cela évite de partager le volume et le nettoyage de volume") and offered to test it the same day [verified: Teams 28/10 with manager]
- 2026-10-28: the manager approved: "ils sont bien, je te laisse avancer"; asked whether to prioritise the CVE work, the manager answered "Migration, on va encore en avoir plus besoin et rapidement que prévu"; the user: "Je pense que le 16 novembre sera bon"; the user asked the manager to handle the managed-service access for recette while the user wrote to the hosting provider [verified: email 28/10, Teams 28/10 with manager]
- 2026-11-12: both test instances (PHP 7 and PHP 8) live on the new server, ahead of the 16/11 deploy milestone [recalled: memory note recette-instances-state, see recette-instances]

## Diagnosis and root cause
- n/a (onboarding and planning). Starting point found by the user: see deployment-repo-design (images and configuration not all in git, managed services installed on the old server)

## What was done
- Roadmap with a proposed order of work, sent on 31/08 and discussed in the first week
- Access set-up (provider tools, local Docker stack with a reference database dump) and an inventory page of every platform and URL
- Discovery of the release process (branches, nightly merge, release times) and of the developers' pain points before touching the pipelines
- Jira drafts of the epic and 9 tickets with dependencies, open decisions and a definition of done; epic created on 16/10
- A dated plan with milestones, a margin, a demo, named decision points and a fallback for an external dependency
- Split of external requests: the manager for the managed services, the user for the hosting provider

## Results and numbers
- Plan approved by the manager on 2026-10-28 [verified: email 28/10]
- Deploy milestone 16/11: both instances live on 12/11 [recalled: memory note recette-instances-state]
- Local Docker stack running within the first week of work (by 12/10) [verified: Teams 12/10 with manager]
- Epic broken down into 9 tickets with blocking links within the second week (14/10) [verified: OneDrive doc 14/10]

## Tools and technologies
Docker Compose (local), Jira (epic), PostgreSQL dumps, Bitbucket, hosting provider access tools

## Decisions by the user
- 2026-08-31 / 10-05: proposed roadmap order ("Ordre proposé") [verified: Teams 31/08, 05/10 with manager]
- 2026-10-14: epic scope (one test instance only; database, managed services, crons, production and the second customer out of scope) and the code/configuration split ("Un changement de config ne déclenche jamais de rebuild") [verified: OneDrive doc 14/10]
- 2026-10-21: proposal to run the managed services in containers with maintained versions (no answer found) [verified: Teams 21/10]
- 2026-10-28: migration plan and milestones; keep the old test instance running; database choice deferred to a dated decision point; managed services in containers as fallback; scope limits [verified: email 28/10]
- 2026-10-28: task split with the manager (managed services vs hosting provider) [verified: Teams 28/10 with manager]
- 2026-10-06: roadmap file with a position on the 10 audit priorities and a 3-month order of work [verified: local file, 06/10] — written by the user [recalled: user statement 2026-12-28]
- By 2026-11-05: the plan's database option settled as separate databases on the shared recette database server, not a PostgreSQL container (in place from 05/11, see recette-instances) — decided by the user [recalled: user statement 2026-12-28]

## What the user refused or ruled out
- Functional tests and copying existing documents, kept out of the migration scope [verified: email 28/10]
- Presenting the Docker migration as the answer to the audit's priorities [verified: local roadmap file 06/10] [recalled: user statement 2026-12-28 — the file is the user's]

## Lessons / reusable patterns
- Send a proposed order of work before starting; it gives the manager visibility from day one
- Break an epic into tickets with explicit blocking links, open decisions and a definition of done before starting
- Ask the developers what hurts before changing their workflow
- A migration plan needs dated milestones, a margin, a demo, explicit decision points and a fallback for each external dependency
- Keep the old environment running until the new one is proven
- Learn the release process (branches, merge times, release windows) before automating it

## Evidence (private)
Teams chats with the manager 31/08, 05/10, 07/10, 12/10, 16/10, 22/10, 28/10; Teams chats with a senior developer and a team channel 08/10–16/10; external mobile team channel 09/10–12/10; Teams with a QA/dev colleague 09/10; group chat 21/10; calendar (one-to-ones 13/10 and 27/10, provider-access meeting 12/10); OneDrive "jira-epic-testci-docker.md" (14/10) and platform URL page (12/10); local file RoadmapV1.md (06/10); email "planning et jalons" 28/10; Jira epic IDT-16085

## Open questions for the user
- Is the local file "Plan d'action — Audit technique & migration Docker" (06/10, yours) the same roadmap you sent on 31/08 with part 3 "Ordre proposé", and did the manager accept that order?
- Were the 9 tickets created in Jira as drafted on 14/10?
- Did you answer the external mobile developer's proposal to set up CI builds for the mobile apps, or restrict the cloud API keys?
- Was the Docker 29 image-mount idea tested?
- Was the 19/11 demo held, and how was it received?

# Experience log drafts — October to November 2026 (with December follow-ups)

23 topic drafts rebuilt from the deployment repository history (252 commits, 64 pull requests), the user's commits in three other repositories, AI-agent memory notes, session transcripts (from 2026-10-29), desktop documents, and the user's emails and Teams messages of October–November 2026 (66 dated facts and decisions). Each event is marked `[verified: …]` (commit / PR / ticket / document / email / Teams message / provider ticket) or `[recalled]` (memory note or conversation only). Most code was written with an AI coding agent; the drafts separate the user's own part (decisions, corrections, refusals, server work, verification). Instructions the user received from the manager are written in Context as "Instruction from the manager", never as the user's decisions.

## Topics

| File | Title | Period | Domains | Proposed role | Open questions |
|---|---|---|---|---|---|
| 2026-10-onboarding-and-migration-plan.md | Onboarding, roadmap and the plan for moving the test environment to Docker | 2026-10-05 → 2026-11-12 | collaboration, containers, infrastructure | led, implemented (was led) | 5 |
| 2026-10-php-cve-response.md | PHP CVE response in October: production mitigation check and a fix design for the Kubernetes test environments | 2026-10-21 → 2026-10-28 | security, containers, ci-cd | contributed (unchanged: the manager applied the production change) | 2 |
| 2026-10-deployment-repo-design.md | Deployment-as-code repository for a legacy PHP platform moving to Docker | 2026-10-14 → 2026-12-17 | containers, ci-cd, documentation, collaboration | led, implemented (was designed) | 3 |
| 2026-10-antivirus-container.md | Antivirus scanning service (ClamAV) moved into a shared container | 2026-10-22 → 2026-11-23 | security, containers, observability | led, implemented (was decided) | 2 |
| 2026-10-ai-orchestration.md | AI assistant service: from learning agentic patterns to proposing to run it in the deployment platform | 2026-10-29 → 2026-12-21 | containers, ci-cd, observability, cost | designed (unchanged: proposal waiting for the team) | 3 |
| 2026-11-server-preparation.md | Preparing a hardened, provider-managed Linux server for Docker | 2026-10-22 → 2026-12-21 | infrastructure, storage, security, documentation | led, implemented (was implemented) | 5 |
| 2026-11-ci-cd-pipeline.md | CI/CD: image builds and automatic deployments across three repositories | 2026-11-02 → 2026-12-17 | ci-cd, containers, collaboration | led, implemented (was designed) | 1 |
| 2026-11-app-images.md | Container images for a legacy PHP 7 / PHP 8.4 application | 2026-11-02 → 2026-12-01 | containers, ci-cd | led, implemented (was implemented) | 1 |
| 2026-11-smoke-and-reboot-test.md | End-to-end smoke test after each deployment, and the reboot incident that added a reboot test | 2026-11-02 → 2026-11-26 | ci-cd, containers, infrastructure, documentation | led, implemented (was implemented) | 2 |
| 2026-11-ai-assisted-ops-and-runbooks.md | AI-assisted operations: runbooks as agent skills, working rules, and team documentation | 2026-11-02 → 2026-12-21 | documentation, collaboration, ci-cd | led, implemented (was led) | 3 |
| 2026-11-network-flows.md | Network flows of a test server behind a hosting provider's load balancer and proxy | 2026-10-26 → 2026-11-18 | network, security, collaboration | led, implemented (was led) | 3 |
| 2026-11-recette-instances.md | Deploying the PHP 7 and PHP 8 test instances on the new Docker server | 2026-11-04 → 2026-12-08 | containers, databases, infrastructure, documentation | led, implemented (was implemented) | 2 |
| 2026-11-partner-sftp.md | Partner SFTP on SFTPGo, and the migration of legacy ProFTPD accounts without password resets | 2026-11-05 → 2026-12-21 | storage, security, containers, databases, documentation | led, implemented (was led) | 3 |
| 2026-11-mercure-diagnosis.md | Diagnosing real-time push (Mercure) failures on the new environment | 2026-11-10 → 2026-11-17 | network, security, collaboration | led, implemented (was led) | 2 |
| 2026-11-angular-front.md | Serving the new Angular front next to the legacy PHP front (path-based routing) | 2026-11-12 → 2026-12-01 | containers, ci-cd, network, observability | led, implemented (was decided) | 1 |
| 2026-11-datadog-observability-as-code.md | Monitoring as code: Datadog configuration managed with Terraform (GitOps) | 2026-11-16 → 2026-12-15 | observability, ci-cd, security, cost | led, implemented (was designed) | 3 |
| 2026-11-log-quality.md | Log quality: correct status, structure and coverage for a legacy PHP stack in Datadog | 2026-10-15 → 2026-11-26 | observability, containers | led, implemented (was designed) | 2 |
| 2026-11-log-volume-cost.md | Log volume, daily quota and the observability bill | 2026-11-17 → 2026-12-17 | observability, cost | led, implemented (was decided) | 3 |
| 2026-11-image-retention.md | Image retention on the server and in the container registry | 2026-11-18 → 2026-12-17 | containers, storage, cost, ci-cd | led, implemented (was decided) | 1 |
| 2026-11-prod-inventory.md | New production server: network and settings requests, read-only inventory of the current server, and a production web-server fix | 2026-11-06 → 2026-12-16 | infrastructure, storage, network, documentation | led, implemented (was implemented) | 4 |
| 2026-11-qa-regression-support.md | Making the new environment pass the QA end-to-end suite: layer-by-layer failure analysis | 2026-11-25 → 2026-12-15 | containers, observability, collaboration, documentation | led, implemented (was led) | 2 |
| 2026-11-nightly-db-restore.md | Nightly database reset of the test instances, and the outage it caused | 2026-11-30 → 2026-12-21 | databases, ci-cd, observability | led, implemented (was decided) | 2 |
| 2026-11-security-vuln-triage.md | Vulnerability triage of a customer security report, image scanning and patching | 2026-11-30 → 2026-12-17 | security, ci-cd, containers, collaboration | led, implemented (was led) | 4 |

59 open questions in the drafts after the role rule of 2026-12-28 (69 before; the earlier count of 65 was out of date); 58 after removing one duplicate (listed once below).

## Proposed roles after the communications merge

- No existing role was raised or lowered. The communications confirm several roles (network-flows: the provider tickets were written and sent by the user; angular-front: the path-based proposal was approved by the manager; recette-instances: URL scheme proposed by the user and approved).
- They also show where an idea came from someone else, now stated in the role lines: the dedicated deployment repository was the manager's suggestion (deployment-repo-design; role now "led, implemented" under the 2026-12-28 rule, the instruction stays in Context); SFTPGo was the manager's requirement (partner-sftp); stay on Debian 12, Angular after PHP 8, keep Composer dev dependencies, migration before the Kubernetes CVE fix, wire all of Datadog before reviewing cost were the manager's instructions.
- New topics: onboarding-and-migration-plan = "led" (the user wrote the dated plan with decision points and fallback, and had it approved); php-cve-response = "implemented" at first, lowered to "contributed" in the second pass (see below: the manager says he applied the production change; the Kubernetes fix stayed a design because the manager set the migration first).

### Second pass on October (05/10 → 28/10)

- php-cve-response lowered from "implemented" to "contributed": the manager wrote on 24/10 that he had applied the production and test mitigation himself the day before; the user's 28/10 email reports the change in the passive voice. To restore "implemented", the user must confirm they made the change.
- onboarding-and-migration-plan stays "led" and gains evidence: the Jira drafts of the epic and 9 tickets written by the user on 14/10, the platform URL page (12/10), the provider-access meeting they organised (12/10), the developers' pain-point questions (15/10), the managed-services-to-containers proposal (21/10), the Docker 29 image-mount proposal (28/10), and a local roadmap file of 06/10 that is probably the "Ordre proposé" roadmap.
- network-flows: the architecture question to the provider was open before 26/10 and answered on 27/10 (not 29/10); period start moved.
- deployment-repo-design: the 14/10 epic drafts already contain the code/config split principles; period start moved to 14/10.
- antivirus-container and log-quality: October details added (first ClamAV analysis with the memory figures and the rejected shared-network option; the 15/10 discussion on logs and dashboards).
- No new topic: the mobile release-flow exchanges (08–12/10) and the feature-flag opinion (28/10) have no outcome found; kept as events in onboarding-and-migration-plan and in the communications file.

## Role rule applied 2026-12-28

The user's rule: "All the manager or team approved work can be marked as I lead and implement, because they accept what I proposed, so if it's marked to be discussed which means it's me who has the 100% authority on the infra subject." Applied as follows:

- Work the user proposed and the manager or team accepted: "Proposed role: led, implemented", with a one-line reason (several roles on one line allowed).
- Infra decisions where the sources do not say who decided: credited to the user under "Decisions by the user", marked "infra authority: decider not recorded" (or "approval not recorded"); the matching "who decided…?" questions are removed.
- Manager instructions stay in Context as "Instruction from the manager" (dedicated repository, Debian 12, SFTPGo, Composer dev dependencies, Angular after PHP 8, Datadog wiring first, reuse of the production database server). The work done within them is "led, implemented"; the instruction itself is not rewritten as the user's idea.
- Not applied where a source shows someone else did the work, or the work is not accepted yet: php-cve-response stays "contributed" (the manager wrote he applied the production change; the script fix came from a senior developer; the Kubernetes design was not approved for implementation). ai-orchestration stays "designed" (the proposal waits for the service's developers and the CTO, and the user chose not to merge before they agree). prod-inventory: "who ordered the machine" stays open because the manager created the provider tickets.
- Read broadly: six topics have no recorded approval, but every decision in them is the user's own infra decision: image-retention, nightly-db-restore, mercure-diagnosis, security-vuln-triage, qa-regression-support, ai-assisted-ops-and-runbooks. They moved to "led, implemented" under the "100% authority on the infra subject" part of the rule. The user can revert any of them.
- Marks, numbers, dates and evidence are unchanged. The user is "they" / "the user" in every draft.
- Result: 10 questions removed, 3 narrowed (antivirus October choice, manager/CTO identity) or moved to status (ai-orchestration acceptance); 59 left in the drafts, 58 below.

## Overlaps merged

- Legacy cleanup of the recette server → merged into **server-preparation** (not a separate topic).
- Twig cache, legacy mails, seed-data API, file storage fixes → merged into **qa-regression-support** (each is a cause found during the QA analysis); the seed-data fix is also mentioned in recette-instances.
- PHP 8.4.28/8.4.29 and libssh2 patches → placed in **security-vuln-triage**, not in app-images.
- December SFTP account migration (ProFTPD → SFTPGo) → merged into **partner-sftp**.
- Datadog bill analysis (leftover namespace, containers) and the HCP Terraform outage → merged into **log-volume-cost**.
- Reboot incident of 2026-11-19 and the config-volume fix → merged into **smoke-and-reboot-test**.
- Worker transport measurement → in **recette-instances**.
- Front healthcheck log filter → in **angular-front** (also counted in log quality).

### Merges done with the communications (October–November emails and Teams)

- Onboarding, access, release/Git workflow discovery, roadmap, migration epic and the 28/10 plan with milestones → one new topic **onboarding-and-migration-plan** (not three).
- October PHP CVE work (production php.ini mitigation of 22/10, Helm ConfigMap / ArgoCD fix design of 28/10) → one new topic **php-cve-response**. Kept apart from security-vuln-triage (different period, trigger and systems).
- New production server planning (request texts of 06/11, manager's decision to reuse the production database server) → merged into **prod-inventory**, retitled.
- Provider requests: inbound/outbound network parts (architecture validation, load balancer, DNS, proxy allow-list, open HTTPS, proxy flows) → **network-flows**; Docker kernel settings, cleanup, Debian 12/13, sudo → **server-preparation**.
- Mail catcher password decision → **network-flows**; SFTPGo requirement, SFTP host name and the shared-login finding → **partner-sftp**; crons as containers, URL scheme, Redis databases, meetings → **recette-instances**; repository access tokens → **ci-cd-pipeline**; Composer dev dependencies → **app-images**; patch reboot and the alerts on another server → **smoke-and-reboot-test**; seed data, 18/316 run, test pipeline view, mail debugging → **qa-regression-support**; Datadog cost estimate and backfill explanation → **log-volume-cost**; dashboard review gate → **datadog-observability-as-code**; early logging opinion → **log-quality**; ClamAV update pattern → **antivirus-container**; customer security question → **security-vuln-triage**.

### Open questions resolved by the communications

- angular-front: "Was your path-based analysis accepted?" → yes, approved by the manager on 12/11 ("J'en pense que c'est très bien… beaucoup plus rapide").
- smoke-and-reboot-test: "Who ran the reboot?" → the hosting provider's patch reboot (Teams 19/11).
- qa-regression-support: "Was the nightly login outage fixed by PR #49?" → already answered in the nightly-db-restore draft (verified 2026-12-17); moved into the body.
- Partly answered and rewritten: deployment-repo-design (repository split: the dedicated repository was agreed with the manager on 16/10), datadog (dashboard: shown to the manager on 26/11, team showing pending his review), log-volume-cost (the "colleague" who reported the log burst was the manager; the user's explanation is now verified).

## Possible merges I was unsure about

- **smoke-and-reboot-test**: the reboot incident could be its own "incident" file (strong CV story: outage → root cause in an upstream Docker issue → design change → acceptance test).
- **network-flows** and **recette-instances**: both are part of "bringing the first instances online"; kept apart because the network work (provider load balancer, proxy, hairpin) stands alone.
- **mercure-diagnosis** could fold into recette-instances or network-flows; kept apart as a diagnosis story.
- **app-images** and **security-vuln-triage** (PHP patches) — merged one way, could go the other.
- **log-quality** and **log-volume-cost** could be one "Datadog logs" file; kept apart (quality vs cost).
- **ai-orchestration** is mostly December work plus October learning; could move to the December candidates.
- **ai-assisted-ops-and-runbooks** overlaps all topics (every topic mentions the AI agent); could become a short cross-cutting note instead.
- **php-cve-response** and **security-vuln-triage** could become one "security" topic for a shorter CV.
- **onboarding-and-migration-plan** could be split again if the plan alone is wanted as a project-management story.

## December-only candidates (not drafted)

- Load and performance testing: production baseline from logs, k6 smoke test on a cloud runner, APM for load tests (PR #43, epic IDT-22102).
- API v2 rate limit per real client in nginx, observation mode during load tests (PR #42, #44, IDT-21754).
- Production CPU incident of 2026-12-02: an integration client looping on the API used about two thirds of production CPU.
- Managed-services monitoring (RabbitMQ, Redis, Mercure, Node.js) from the Datadog agent, replacing an abandoned Prometheus stack (IDT-22250, PR #54–#56, #58, #60, #64).
- Third recette server (bare machine, dedicated load-test database idea).
- Datadog APM on the application images (PR #43, IDT-22098).

## Questions for the user

Deduplicated, after the 2026-12-28 role rule. Grouped by importance for a CV (remaining role and decision questions first, then numbers and dates, then status), and by topic inside each group. Items marked *(unclear in communications)* come from the communications file's "needs the user" list. 58 questions: 15 + 12 + 31.

### 1. Role and decisions

**php-cve-response**
- Who applied `session.upload_progress.enabled = Off` in production and on the test environment: you on 22/10 at 14:29 (your email's times), or the manager on 23/10 (his 24/10 message: "hier midi j'ai appliqué le fix manuellement sur testci et la prod")? Or did you only check his change? *(unclear in communications, second pass)*

**prod-inventory (new production server)**
- Who ordered the new machine? The manager created the provider tickets on 06/11, while a memory note says on 26/11 the order had been sent by you. Two requests, or is one source wrong?

**onboarding-and-migration-plan**
- Is the local file "Plan d'action — Audit technique & migration Docker" (06/10) your roadmap with part 3 "Ordre proposé"? Who wrote its "our position" column on the audit priorities, and did the manager accept that order?
- Were the 9 tickets drafted on 14/10 created in Jira as written, and reviewed with anyone first? (also asked in deployment-repo-design)
- Did you answer the external mobile developer's proposal (12/10) to set up CI builds for the mobile apps, or restrict the mobile cloud API keys (09/10)?

**deployment-repo-design / app-images**
- The October analyses (deployment workflow, repository split, shared-volume choice) are yours per the communications: written alone or with an AI agent? Were they presented or approved?
- Are the manager (dedicated repository, 16/10) and the CTO (Dockerfile and build in the deployment repo, 29/10) the same person?
- Did you write the PHP 7 image yourself or adapt the developers' Dockerfile?

**server-preparation**
- Debian 13: on 02/11 you told the provider their offer was of interest and suspended the cleanup; the same day the manager said to stay on Debian 12; the cleanup was applied on 04/11. In which order did this happen, and what made you resume? *(unclear in communications)*
- The provider requests were sent by you: did you write them yourself in French or adapt AI drafts?

**qa-regression-support**
- What did you recommend to the manager on 26/11 about the blocking test pipeline and the test design, and was it adopted?

**security-vuln-triage**
- Who sent the answer to the customer?

**ai-orchestration**
- Is the AI course (name, dates, certificate) something you want in the CV?

**ai-assisted-ops-and-runbooks**
- Do you want "AI-assisted DevOps" as a CV headline, or as a line under tools?
- The README and runbooks are in French: written by you, by the agent, or both?

### 2. Numbers and dates

**network-flows**
- The memory notes say the DNS records were created on 05/11, but the DNS and load-balancer ticket was rewritten on 12/11 (name moved to the product domain) and closed on 13/11. Which date is right for each public name?
- Was the partner SFTP virtual server (TCP 40000) finally ordered, and at what cost?

**server-preparation**
- Exact time spent on the server preparation (days)?
- The provider request of 02/11 already listed the Docker kernel blockers, while the memory note places the request on 04/11. Was the 04/11 request a follow-up?

**recette-instances**
- How long did the first instance take vs. the second one with the runbook (hours)?

**datadog-observability-as-code**
- Did the 6-hour budget hold for the first usable version (index + agent), and how long did the whole thing take?

**ci-cd-pipeline**
- How many deployments ran automatically by end of December?

**smoke-and-reboot-test**
- How long were the instances down on 2026-11-19, and who noticed first?

**security-vuln-triage**
- How many Jira tickets were created in total, and were any fixes shipped by the developers?

**antivirus-container**
- The monitor uses 2 days; you mentioned 3 days as the real problem threshold: which one is final?

**image-retention**
- Has the monthly registry cleanup been done once? How much space did it free?

**log-volume-cost**
- Is the quota still reached at night after the filter (check after 2026-12-15)?

### 3. Status and outcomes

**onboarding-and-migration-plan**
- Was the 19/11 demo held, and how was it received?
- Was the Docker 29 image-mount idea (28/10) tested?

**php-cve-response**
- After "migration first", was the Helm ConfigMap fix applied on the Kubernetes environments, and was the PHP 8.4.27 image rebuild run?

**antivirus-container**
- Was the "conditions to be confirmed by the infra team" step of the October choice done?

**ai-orchestration**
- Has the proposal to run the assistant in the deployment repo been accepted by the service's developers and the CTO (PR #62 still marked do-not-merge)?
- Did you tell the service's developers about the degraded production assistant, and was it fixed?

**network-flows**
- Did the provider open all HTTPS destinations (asked 12/11) or only the listed domains? What did they answer on the proxy-flow request for the Mercure and AI hosts (closed 18/11)? *(unclear in communications)*

**prod-inventory**
- Was the inventory completed (cron/workers, external services, network areas) and summarised for the migration?
- How did you detect the front 404 on 2026-12-16 (report from a user, monitoring, yourself)?
- Delivery date of the new production server?

**partner-sftp**
- Production cutover date?
- Did the developers fix the two SFTPGo client bugs?
- Was the real test account login done after the holidays?

**datadog-observability-as-code**
- Was the dashboard reviewed by the manager and shown to the developers? Do they use it, any feedback?
- Has the compliance point (metrics and logs leaving the health-data servers) been raised with the provider or the DPO?

**ai-assisted-ops-and-runbooks**
- Was the presentation given to the developers? When, and what feedback?

**mercure-diagnosis**
- Has the separate subscriber secret (IDT-17599) been implemented, and the token check reactivated?
- Did the same key mismatch exist on production?

**qa-regression-support**
- Did you raise the missing translation files with the developers?

**security-vuln-triage**
- The out-of-report finding removed from the customer document: was it ticketed separately?
- Was the nightly scan schedule created in Bitbucket after the merge?

**smoke-and-reboot-test**
- Has the reboot test been run again since the fix, with what result?

**server-preparation**
- Was the decoy-file analysis shared with anyone (security team)?

**recette-instances**
- Is the "one container per transport" branch still planned for production?

**angular-front**
- Still open per memory: where to build the front long term, prefix-less config, the mail-templates folder variable — any update?

**log-quality**
- Are monitors or widgets on request duration planned?
- The legacy trace log file: was its volume checked?

**log-volume-cost**
- Did you contact the owners of the leftover namespace, or did it stop on its own?
- Who schedules the evening test run?

**nightly-db-restore**
- Why was the PHP 7 instance (restored at 00:40 with the same settings) not affected by the nightly outage?
- Is PR #38 (schedule comment) to be merged or closed?

# Monitoring as code: Datadog configuration managed with Terraform (GitOps)
Period: 2026-11-16 → 2026-12-15
Domains: observability, ci-cd, security, cost
Proposed role: led, implemented — work done within the manager's instruction of 17/11 to wire every environment into Datadog (see Context); the user, new to Datadog (background Grafana/Loki/Prometheus), set the GitOps goal, the constraints (no impact on existing setup, reproducible per server, health-data hosting) and reviewed the dashboard and every monitor message panel by panel; Terraform code written with an AI agent

## Context
The company already paid for a Datadog organisation (EU site) used by other teams with hand-made objects. The new recette server had no monitoring. The user had a 6-hour budget to give the team resource alerts and a log dashboard with keyword search for developers, and wanted every Datadog change traceable in git.

Instruction from the manager (17/11): wire 100 % of the environments into Datadog first, then review the cost with the service delivery manager [verified: Teams 17/11 with manager].

## Events
- 2026-11-16: goals and budget stated by the user — "The resouces managed and alert / The log dashboard filter by keyword for the developpers ... i have 6 hours for this work"; "Is it possible to use gitops approach to know exactly what we are doing on datadog instead of mannaul operation" [recalled: transcript 2026-11-16]
- 2026-11-16: design constraints from the user: Terraform state in a free hosted backend ("It's okay that the data leaving the EU"), code in the deployment repo and "reproduce the config to others envrionmetns server too", Terraform must not run inside the health-data perimeter, "Don't need local monitor" [recalled: transcript 2026-11-16]
- 2026-11-16: agent outbound flows tested from the server, both via the provider proxy and direct; no request sent to the provider [recalled: transcript 2026-11-16, memory note datadog-decisions]
- 2026-11-16: Datadog agent added to the infra stack, started only on servers that have a datadog.yaml; containers tagged instance → env, role → service [verified: 9cc7d55, 7d4ff62]
- 2026-11-17: "i'd like to use terraform, and i don't want to impact the current workflow either" → Terraform manages a log index per server placed first in the index order, the other indexes read from Datadog without managing their content; plan on PR, apply on merge, on cloud runners; scoped service-account token, no API/app keys for Terraform [verified: 9281e34, 0fa6b20, e695e1a, PR #16 authored by the user] [recalled: transcript 2026-11-17, memory note datadog-decisions]
- 2026-11-17: the user (org admin) asked to read the Datadog contract before setting retention and quota: indexed logs 15-day retention, 10 committed hosts → recette index 15 days, 100k logs/day quota [recalled: transcript 2026-11-17, memory note datadog-decisions]
- 2026-11-19: CV/interview summary of the Datadog/Terraform work requested by the user and saved on their desktop [recalled: transcript 2026-11-19]
- 2026-11-23: 9 monitors per server, written once for every server: host stopped reporting, container not running, restart loop, disk, CPU, memory, scheduled job failed, errors in logs, antivirus signatures older than 2 days; each states what, when, gravity (P2/P3), who; recette notifies by email; deployment one-off containers excluded; backtested on 3 days of data [verified: 03a35e7, PR #27]
- 2026-11-24: developer dashboard per server: 7 sections, 19 widgets, template filled per server [verified: 3a16b0a, PR #28]
- 2026-11-24: review by the user, section by section: "change is it up title as : Server overview"; counts instead of sparklines; one search link with filters instead of one per instance — "if the future we have like 6 instance we will have 6 plateform and we will need change terraform files right ?"; links only on the server's index; monitor messages — "the message is not naturally to read, and managed by terraform is useless"; "what it measures, usual level and threshold is a good one"; "i'd like to do it from datadog to avoid to go to server"; "also add the necessary server inverstigation command" [recalled: transcript 2026-11-24] [verified: 7b58062, d48a931, dc79206, 0ba6e7c, PR #29]
- 2026-11-25: the manager asked whether the Datadog metrics show the stack's performance during tests [verified: Teams 25/11 with manager]
- 2026-11-25: message layout fix (Datadog stored messages indented, shown as code) [verified: 2dafb8d, PR #30, merged 2026-12-07]
- 2026-11-26: the user presented the developer dashboard of the recette platforms (server, container, web request, cron and worker health, error views for developers) to the manager, who asked to review it before it is shown to the team [verified: Teams 26/11 with manager]
- 2026-12-07: APM tracing added on the test platform for the load tests (see load-testing) [verified: PR #43]
- 2026-12-09..15: hosted Terraform service suspended after a security incident on its side; the user decided to wait rather than change Datadog by hand; manual datadog-apply pipeline added and applied on 2026-12-15 [recalled: memory note datadog-recette-quota] [verified: ecef916, PR #48]
- 2026-12-17..28: the same Terraform and agent setup extended to the managed messaging, cache, real-time and AI services (see managed-services-monitoring) [verified: PR #54, #55, #56, #58, #60, #64]

## Diagnosis and root cause
- A new index must be ordered before the catch-all index or its logs land there; Terraform cannot own only part of the order, so it reads the others from Datadog and keeps their order [recalled: memory note datadog-decisions] [verified: e695e1a]

## What was done
- Terraform module per server (index, monitors, dashboard), defaults + one override file per server, discovery by folders
- Pipelines: plan on PR, apply on merge, manual apply
- Agent as a compose service in the infra stack, proxy for outbound
- Monitor messages: what happened, what it measures, usual level and threshold, links to filtered logs and dashboard, read-only server commands with instance and service filled in

## Results and numbers
- 9 monitors, 1 dashboard (19 widgets) per server, all from git [verified: PR #27, #28]
- First Terraform apply 2026-11-17, monitoring live within about a week of the start [verified: commit dates]
- Backtest: "scheduled job failed" would have fired ~3×/day on a real failing job; other monitors green [verified: PR #27]

## Tools and technologies
Datadog (logs, indexes, monitors, dashboards, agent autodiscovery labels), Terraform, HCP Terraform (local execution, state only), Bitbucket Pipelines, Docker Compose, YAML config

## Decisions by the user
- 2026-11-16: GitOps for Datadog; state outside the EU accepted; reproducible per server; no monitoring of developer machines (quotes above)
- 2026-11-16: one Terraform state for now, split when production arrives [recalled: memory note datadog-decisions]
- 2026-11-16: every alert must state what/when/who/gravity; recette alerts by email to the user only [recalled: memory note datadog-decisions]
- 2026-11-17: Terraform without impacting existing workflows (quote above)
- 2026-11-24: dashboard and message changes (quotes above)
- 2026-12-14: wait for the Terraform service instead of hand changes [recalled]

## What the user refused or ruled out
- Manual UI changes in Datadog [recalled: transcript 2026-11-16]
- Cleaning or importing other teams' existing Datadog objects [recalled: memory note datadog-decisions]
- Per-instance dashboard links that need a Terraform change for each new instance [recalled: transcript 2026-11-24]
- Boilerplate in alert messages ("managed by Terraform") [recalled: transcript 2026-11-24]

## Lessons / reusable patterns
- Bring an existing shared SaaS account under IaC incrementally: own only new objects, read the rest as data
- Alert messages are for the person woken up: what, usual level, threshold, link, first commands
- Backtest monitors on real data before enabling notifications
- Write the module once with per-environment data so adding production is mechanical

## Evidence (private)
Follow-up topics: managed-services monitoring (IDT-22250, PR #54–#64), load-testing (APM, PR #43). Commits 9cc7d55, 7d4ff62, 9281e34, 0fa6b20, e695e1a, 03a35e7, 3a16b0a, 7b58062, d48a931, dc79206, 0ba6e7c, 2dafb8d, ecef916; PR #16, #27–#30, #48; Jira IDT-17589. Desktop: Datadog-Terraform-CV.md (2026-11-19, AI-written summary)

## Open questions for the user
- Did the 6-hour budget hold for the first usable version (index + agent), and how long did the whole thing take?
- Has the compliance point (metrics and logs leaving the health-data servers) been raised with the provider or the DPO?
- The manager wanted to review the dashboard before showing it to the team (26/11): was it reviewed and shown to the developers? Do they use it, any feedback?

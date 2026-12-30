# Monitoring managed messaging, cache, real-time and AI services from the Datadog agent, replacing an abandoned Prometheus stack
Period: 2026-12-17 → 2026-12-29
Domains: observability, network, cost, ci-cd
Proposed role: led, implemented — the user set the goal (Datadog replaces the hosted Prometheus stack), the scope (availability and basic load only), approved the design, chose the trimmed metric list against the custom-metric allotment and decided which agent watches which stack; checks, Terraform and scripts written with an AI agent

## Context
RabbitMQ, Redis and Mercure hubs, and the Node.js services of the AI assistant, run on a managed-services platform where no monitoring agent can be installed. There are three stacks: production, a large customer's dedicated stack, and recette. A Prometheus + Grafana stack hosted on the same platform was supposed to monitor them. The rest of the company's monitoring was already in Datadog, managed with Terraform (see datadog-observability-as-code).

## Events
- 2026-12-17: goal decided by the user: Datadog replaces the hosted Prometheus stack; scope: availability of each service plus basic traffic load, no inventory or parity work because Prometheus was barely used; Jira ticket created (recette, production and the customer stack, one dashboard with three views) [recalled: memory note datadog-decisions]
- 2026-12-17: the hosted stack read with the user's read-only access: dashboards created or last updated in June 2025, zero alert rules, Prometheus itself not responding → set up mid-2025 and abandoned [recalled: memory note datadog-decisions]
- 2026-12-17: reachability tested from the recette server: the platform's metrics API is blocked by the hosting provider's TLS-inspecting proxy (a re-signed "URL blocked" page) but reachable direct → the check skips the proxy; no request sent to the provider [recalled: memory note datadog-decisions]
- 2026-12-17: design approved by the user: one OpenMetrics check on the platform's metrics API (allow-list of metrics, label exclusions) for traffic and machine load, plus free TCP and HTTP checks for availability; no service credentials needed (no monitoring user on RabbitMQ, no Redis password); recette first [recalled: memory note datadog-decisions] [verified: 4d7dd18, ea12636, 70e093a, 077c195, PR #54]
- 2026-12-17: merged and live: agent checks generated from server configuration, 3 monitors per server, a shared dashboard; all checks OK, all metrics arriving [verified: PR #54] [recalled: memory note datadog-decisions]
- 2026-12-17: two defects found after the deployment: counter rates inflated about 3× (rate functions over counts), and the "service unreachable" monitor stuck at No Data (a wildcard in the service-check grouping) → fixed: monitor without the wildcard, counters as gauges with derivative() [verified: 8242959, a6309b6, 281e26f, 5a98ca3, PR #55]
- 2026-12-17: derivative() zigzagged and showed a wrong current minute (25 % CPU vs ~1 % real); the user said "change it" → counters converted to per-second rates by the agent itself (type rate), collected every 60 s instead of 15 s (the whole node-exporter page of three stacks every 15 s was pointless), metrics monitor on the last 5 readings [verified: 3dfb0ba, 4bc9f44, 16054bd, PR #56] [recalled: memory note datadog-decisions]
- 2026-12-18: custom metrics: the contract includes 100 (one extra unit ≈ $5/month); the user chose a trimmed list: 36 metrics per stack and 6 per Node.js service (availability, load, traffic, performance, safety, no duplicate), about 120 in total, so a second unit to request [recalled: memory note datadog-decisions] [verified: a0975e6]
- 2026-12-18: one file per watched stack; the file name is the stack tag, so moving a file hands a stack to another server's agent; for now the recette server's agent watches all three stacks and both AI-assistant services (user's decision); AI-assistant health endpoint must answer "status":"ok" [verified: a0975e6, d7f0d2d, 3f9a40f, 238bd88, 33adc29, ab00d11, PR #58] [recalled: memory note datadog-decisions]
- 2026-12-21: merged and verified: data from 3 stacks and the Node.js services, TCP checks 6/6 up, HTTP 4/5 (the production AI assistant down, as expected), custom metrics 53 → 121, a monitor renamed with its ID and history kept, no agent check errors [verified: 31ec333, PR #58] [recalled: memory note datadog-decisions]
- 2026-12-21: the user found an alert title "Mercure or Node.js" unclear → monitors split, service and stack names in every alert title [verified: 67953c0, PR #60]
- 2026-12-21: the new monitor surfaced that the production AI assistant had been "degraded" (0 tools) since at least 2026-12-18; a downtime mutes it until 2027-01-20 and notifies at expiry if still failing (see ai-orchestration) [recalled: memory note ai-orchestration]
- 2026-12-28: disk metrics fixed: label exclusions are joined into one regular expression matched anywhere in the label, so excluding "/" had dropped every mount point since PR #58; anchored exclusions and a disk monitor at 80/90 % [verified: 5dce47e, PR #64]
- 2026-12-29: the user asked why the disk fix (PR #64) had not deployed by itself: the pipeline only triggered on images and instances, never on the scripts folder, so the fix had been run by hand twice (pipelines #374, #379); the user asked to separate the infrastructure, monitoring and managed-services scripts and make the infrastructure ones redeploy the recette infrastructure automatically; shared library and instance files still redeploy nothing, so testers' databases are not reset [verified: 977ec32, d6f5607, PR #69, Jira IDT-22250] [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: after the merge, verified by the agent's uptime and the metric series: no container recreated (the monitoring agent's uptime kept climbing), all 23 managed-service metrics still reporting, 11 disk monitor groups OK; Terraform made two harmless dashboard changes (an empty field the API re-adds) [verified: pipeline #393, merge commit 4d9b84c]

## Diagnosis and root cause
- Fix merged but not deployed: pipeline trigger rules did not cover the scripts folder [verified: PR #69]
- Inflated rates: rate functions applied to counters sent as counts; the reliable fix was per-second conversion at the agent [verified: PR #55, PR #56]
- Monitor in No Data: a wildcard in the grouping of a service-check monitor [verified: PR #55]
- Missing disks: unanchored label-exclusion patterns [verified: PR #64]
- A proxy block page re-signed by the provider's CA looks like a normal HTTPS answer: check the issuer and the body of a 403 [recalled: memory notes datadog-decisions, third-test-server]

## What was done
- Remote checks (TCP, HTTP, OpenMetrics) from an existing agent for services where no agent can run
- Check configuration generated from one file per stack; monitors and dashboard in Terraform
- Metric budget: allow-list per service type sized to the custom-metric allotment

## Results and numbers
- 3 stacks, 11 services (RabbitMQ, Redis and Mercure in each stack, plus 2 Node.js services) watched from one agent; 6 TCP and 5 HTTP availability checks [recalled: memory note datadog-decisions]
- Custom metrics 53 → 121, cost about +$5/month for a second unit, against a hosted monitoring add-on of €148/month that could be cancelled (user's decision pending) [recalled: memory note datadog-decisions]
- A production outage of the AI assistant detected that nobody had noticed [recalled: memory note ai-orchestration]
- 6 PRs merged in 11 days (#54, #55, #56, #58, #60, #64) [verified: merge commits d05bbc8, 640f27f, 2b6e33c, 31ec333, 0c95dc7, e6cc688]

## Tools and technologies
Datadog agent (OpenMetrics v2 check, tcp_check, http_check, service checks, downtimes, custom metrics), Terraform, Docker Compose, Bash (config generation), Prometheus node_exporter metrics, RabbitMQ, Redis, Mercure, Node.js, Grafana (read-only)

## Decisions by the user
- 2026-12-17: Datadog replaces the hosted Prometheus stack; availability and basic load only [recalled: memory note datadog-decisions]
- 2026-12-17: design approved, recette first; per-second rates at the agent ("change it") [recalled: memory note datadog-decisions]
- 2026-12-18: trimmed metric list (36 per stack, 6 per Node.js service) [recalled: memory note datadog-decisions]
- 2026-12-18: the recette agent watches all stacks for now; move them to each server's agent later [recalled: memory note datadog-decisions]
- 2026-12-21: clearer alert titles (service and stack) [verified: PR #60]
- 2026-12-29: separate infrastructure, monitoring and managed-services scripts; infrastructure scripts redeploy automatically [verified: PR #69]

## What the user refused or ruled out
- An inventory or parity project with the old Prometheus setup [recalled: memory note datadog-decisions]
- A request to the hosting provider while the direct flow works [recalled: memory note datadog-decisions]

## Lessons / reusable patterns
- Read what the old monitoring really does (alert rules, last update) before migrating it
- Send counters as per-second rates at the collector; verify a rate against a hand-computed value
- Tag by stack, not by host, so a check can move between agents
- Budget custom metrics before adding series; keep only availability, load, traffic, performance and safety
- Avoid wildcards in service-check monitor groupings; anchor exclusion regexes
- When a merged fix does not deploy, read the pipeline's trigger rules before blaming the change; scope triggers by what each path really redeploys, and prove after the merge that nothing was restarted

## Evidence (private)
Commits 4d7dd18, ea12636, 70e093a, 077c195, 8242959, a6309b6, 281e26f, 5a98ca3, 3dfb0ba, 4bc9f44, 16054bd, a0975e6, d7f0d2d, 3f9a40f, 238bd88, 33adc29, ab00d11, 67953c0, 5dce47e; PR #54, #55, #56, #58, #60, #64; Jira IDT-22250; 2026-12-29: commits 977ec32, d6f5607, PR #69 (merge 4d9b84c), pipelines #374, #379, #393

## Open questions for the user
- Was the hosted monitoring add-on (€148/month) cancelled, and the second custom-metric unit requested?
- Have the production and customer-stack checks moved to their own servers' agents (after the new production server)?

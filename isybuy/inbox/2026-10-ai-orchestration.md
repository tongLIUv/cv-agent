# AI assistant service: from learning agentic patterns to proposing to run it in the deployment platform
Period: 2026-10-29 → 2026-12-21
Domains: containers, ci-cd, observability, cost
Proposed role: led, implemented (was designed) — infra work (user statement 2026-12-28): the user built and tested the container image and its build pipeline [verified: PR #62] [recalled: user statement 2026-12-28], framed their learning as "DevOps for AI infrastructure", found nobody had noticed the production assistant was degraded, and set the direction to run it in the deployment repo; code written with an AI agent. Status: PR open as do-not-merge, waiting for the service's developers and the CTO; the user chose not to merge before they agree

## Context
The company's application has an AI chat assistant: an orchestration service plus an MCP server exposing ~100+ tools on the application API, maintained by developers in its own repository and deployed by hand to two managed Node.js services (test and production). It had no logs or monitoring in the company's observability stack. In parallel the user was following an AI agents / MLOps course.

## Events
- 2026-10-29: the user stated their learning goal: "i don't want to be the ai devleoper or llmops, i am DevOps, i want to use AI solution for my devops work, for AI Infra"; course exercises (LangChain agents) mapped to the company's assistant [recalled: transcript 2026-10-29]
- 2026-11-10/12: the assistant's managed-service host was blocked by the hosting provider's proxy URL filter on the recette server; included in the user's request to open the filter [recalled: memory note recette-instances-state]; the request (Mercure and AI orchestration hosts) was sent on 12/11 and closed by the provider on 18/11, answer not read [verified: provider ticket 12/11–18/11]
- 2026-12-18: availability checks added in Datadog for the managed services, including the assistant's health endpoint (must answer "status":"ok") [verified: 33adc29, ab00d11, PR #58]
- 2026-12-21: finding: the production assistant answered "degraded" with 0 MCP tools since at least 2026-12-18, and nobody had noticed; no assistant calls in production access logs since 2026-12-07 (feature off by default per client) [recalled: memory note agentic-orchestration] [verified: PR #62 description]
- 2026-12-21: a Datadog downtime mutes the production assistant's health monitor until 2027-01-20 and notifies at expiry if it is still failing [recalled: memory note agentic-orchestration]
- 2026-12-21: the user's direction: manage all infrastructure in the deployment repo, including this service (one container per server, image built by the pipeline, code stays in its repo); not decided, needs the service's developers and the CTO [recalled: memory note agentic-orchestration]
- 2026-12-21: image prepared on a branch: Node.js 26 LTS, same launcher as the managed service, non-root, health check, no secret in the image; manual build pipeline (the user removed the automatic branch trigger), Trivy report, skill to build/test/upgrade; local test: 245 MB, 105 tools, API without token → 401, MCP not reachable from outside; PR opened as "[DO NOT MERGE]" [verified: d54a2d3, 29daf76, PR #62 open] [recalled: memory note agentic-orchestration]
- 2026-12-21: the user created the read-only repository token for the build, and decided to leave the assistant's callback address empty on recette for now and not to list planned network flows before the deployment PR [recalled: memory note agentic-orchestration]

## Diagnosis and root cause
- "Degraded" = the orchestration is not connected to the MCP server; with no logs or monitors in the company stack, the outage went unseen [recalled: memory note agentic-orchestration]
- Node.js ignores HTTPS_PROXY by default, so outbound calls to AI providers need direct flows or explicit proxy support [recalled: memory note agentic-orchestration]

## What was done
- Health monitoring of the assistant services in Datadog (part of the managed-services monitoring work)
- Container image and pipeline ready, deployment deliberately left out pending decision

## Results and numbers
- Managed services cost: €15 + €29 per month (test + production) [recalled: memory note agentic-orchestration]
- Image 245 MB, 105 tools exposed in the local test [verified: PR #62]

## Tools and technologies
Node.js 26, Docker, MCP (Model Context Protocol) server, AI orchestration service, Bitbucket Pipelines, Trivy, Datadog HTTP checks, LangChain (learning)

## Decisions by the user
- 2026-10-29: learning focus on AI infrastructure, not AI development (quote above)
- 2026-12-21: run the assistant in the deployment repo (proposal, not decided); no automatic build trigger; callback address left empty on recette [recalled: memory note agentic-orchestration]

## What the user refused or ruled out
- Merging before the developers and the CTO agree [verified: PR #62 title]
- Toy course exercises without link to real work [recalled: transcript 2026-10-29]

## Lessons / reusable patterns
- A service outside the platform's logging and monitoring can be down for days unseen
- Prepare the image and pipeline as a proposal; leave deployment to an explicit team decision
- AI services are ordinary workloads: same pipeline, registry, scan and monitoring as the rest

## Evidence (private)
Commits 33adc29, ab00d11, d54a2d3, 29daf76; PR #58, #62 (open, do not merge)

## Open questions for the user
- Has the proposal to run the assistant in the deployment repo been accepted by the service's developers and the CTO (PR #62 still marked do-not-merge)?
- Did you tell the service's developers about the degraded production assistant, and was it fixed?
- Is the AI course (name, dates, certificate) something you want in the CV?

# AI-assisted operations: runbooks as agent skills, working rules, and team documentation
Period: 2026-11-02 → 2026-12-30
Domains: documentation, collaboration, ci-cd
Proposed role: led, implemented — the user's own working rules, runbooks and skills, delivered in the deployment repository (infra documentation, within the user's authority per the role rule); the user set the rules for working with an AI coding agent (approval of each commit, small commits, one answer at a time, causes before fixes, stay on the goal, minimal server changes) and turned each one-time procedure into a reusable runbook/skill; they prepared a deployment presentation for the developer team

## Context
Most of the code and documentation of the new deployment platform was produced with an AI coding agent, while the user operated the servers and owned the decisions. To keep control, traceability and reusability, the user set explicit working rules, and converted each manual procedure into a runbook plus an agent "skill" that guides the next run one pasted block at a time (the servers allow no file copy).

## Events
- 2026-11-02: commit policy: the agent asks before every commit; history of small topical commits, never one big commit [recalled: memory note commit-policy] [verified: first history PR #1 split into 15 topical commits]
- 2026-10-29 / 2026-12-17: answer style: one answer per reply, then the list of still-open questions to choose from — user: "Reply my question one by one, proceed the second until i say go on" [recalled: memory note deployment-answer-style]
- 2026-11-04: minimal server changes: "don't change any permission if not necessary"; one-off server scripts stay local, never in the repository [recalled: memory notes server-minimal-changes, local-one-off-scripts]
- 2026-11-05: prepare-server skill (provider requests, disks, Docker, runner, checks), copy kept for other agents [verified: fc16d89, PR #12, 94dda89]
- 2026-11-12: deploy-instance runbook and skill, written right after the first deployment and used the same day for the second instance [verified: ddb1974, fb66bf6] [recalled: transcript 2026-11-12]
- 2026-11-18: team presentation document (French) on the new recette deployments; the agent proposes additions when the architecture or workflow changes [verified: Desktop "Deploiements recette.docx", 2026-11-18] [recalled: memory note deployment-doc-proposals]
- 2026-11-19..23: reboot test added to runbooks and skills after the outage [verified: 376af2d, PR #24]
- 2026-11-26: method rule: find and sort causes (setup error / improvement / open) with evidence, fixes only when asked [recalled: memory note investigate-before-fixing]
- 2026-12-14: presentation for the developer team (slides) [verified: Desktop "Deploiement - presentation equipe dev.pptx", 2026-12-14]
- 2026-12-15: README section on pipeline and runner secrets and the runner itself [verified: 5c00c16, PR #50]
- 2026-12-17: rules: decided work runs in the background while discussion continues (deletions and risky actions still need a yes); corrections recorded where they build the project overview or the how-to-work; branch naming from the latest main [recalled: memory notes decided-work-in-background, corrections-placement, branch-policy]
- 2026-12-21: migrate-sftp skill (procedure folded from a runbook into one place) and agentic-image skill [verified: c1a13d5, 2e1f14c, PR #63, 29daf76]
- 2026-12-30: team-wide agent setup for the deployment repository (drafted, not yet committed): the user chose to keep path-scoped rule files (monitoring, templates) separate so they load only when matching files are touched, and to keep a saved reviewer agent any colleague can use [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the user asked for a risky-command guard hook with an added section on basic Kubernetes security, opened as its own session [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the user asked for a skill guiding developers to run the application locally with Docker; investigation found an existing local server in the deployment repository and a separate developer Docker repository; design proposal pending, no code before approval [recalled: nightly sweep, conversation of 2026-12-30]

## Diagnosis and root cause
- n/a (way of working)

## What was done
- Four agent skills (prepare-server, deploy-instance, migrate-sftp, agentic-image), each tied to a runbook/README section, copies for other agent tools
- Explicit human-in-the-loop rules: approval per commit and per push, no deletion or risky action without a yes, minimal server changes
- Team documentation in French: presentation document and slides

## Results and numbers
- Second instance deployed the same day as the first, with the new skill [verified: ddb1974 dated 2026-11-12]
- 64 pull requests in the deployment repo in two months, all merged by the user after review (except 4 open, 1 declined) [verified: Bitbucket PR list]

## Tools and technologies
Claude Code (AI coding agent, skills, memory), Bitbucket (PRs, Pipelines), Markdown runbooks, Word/PowerPoint

## Decisions by the user
- 2026-11-02: ask before each commit; small commits [recalled: memory note commit-policy]
- 2026-11-04: no unnecessary server changes; local one-off scripts [recalled: memory notes]
- 2026-11-12: "transform what we do to deploy an isntance so that next time ... it will take less time" [recalled: transcript 2026-11-12]
- 2026-11-26: causes before fixes [recalled: memory note investigate-before-fixing]
- 2026-12-17: background execution of decided work; correction placement [recalled: memory notes]
- 2026-11-02 → 12-21: the README and runbooks (French) are the user's: content and decisions by the user, text produced with the AI agent (see Context) [recalled: user statement 2026-12-28]

## What the user refused or ruled out
- One big commit; unapproved commits or pushes [recalled: memory note commit-policy]
- Side tests and alternative scenarios off the stated goal [recalled: memory note stay-on-the-goal]
- Side fixes on servers during unrelated tasks [recalled: memory note server-minimal-changes]

## Lessons / reusable patterns
- With an AI agent, the human owns decisions, approvals and server actions; encode those boundaries as rules
- Write the runbook during the first manual run; turn it into a guided skill for the next
- Record corrections where they improve the shared understanding, not as loose notes

## Evidence (private)
Commits fc16d89, 94dda89, ddb1974, fb66bf6, 376af2d, 5c00c16, c1a13d5, 2e1f14c, 29daf76; PR #12, #24, #50, #63; Desktop documents of 2026-11-18 and 2026-12-14

## Open questions for the user
- Was the presentation given to the developers? When, and what feedback?
- Do you want "AI-assisted DevOps" as a CV headline, or as a line under tools?

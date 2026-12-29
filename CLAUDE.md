# cv-agent: my career record

Personal and private. It holds what I actually did at work, so that an agent can write a CV tailored to a job description (JD), prepare interviews, and reuse what I learned in my next job. Started at iSYBUY on 2026-10-05 (DevOps).

## Folders

| Folder | What it holds | Who writes |
|---|---|---|
| `inbox/` | drafts of topics, with open questions | Claude |
| `entries/` | validated topics: the fact base | me (Claude moves a draft only when I say "accept") |
| `playbook/` | reusable patterns by domain (infra, network, storage, containers, ci-cd, observability, databases, security) | Claude proposes, I validate |
| `decisions/` | "I chose X over Y because…" | Claude proposes, I validate |
| `cv/` | base CV and one version per JD | Claude drafts, I approve |
| `templates/` | the topic template | — |

## The contract: never invent

1. Every CV line comes from a topic in `entries/` (or, when I allow it, `inbox/`). No fact without a source.
2. Topics, not events: one topic per subject, with dated events. Merge duplicates instead of adding new topics.
3. Each fact is marked **verified** (a trace exists: PR, commit, ticket, email, graph) or **recalled** (memory only). In a CV, recalled facts need my confirmation first.
4. Roles: all infra work is mine: **decided and implemented** by me, and work my manager or team approved counts as **led, implemented** (they accepted my proposal). A manager's instruction stays visible as context. Where a source credits someone else for infra work, keep that source in "Evidence (private)" with my statement, so I know what others may remember.
5. For a given JD you may propose wording a role higher. Show me the change; nothing is raised without my yes.
6. JD requirements with no evidence are reported to me as gaps, never filled.

## Writing a CV from a JD

1. Split the JD into requirements.
2. Show me a gap table first: requirement → topic(s) → covered / partial / gap.
3. Write the CV using the JD's vocabulary only where a topic supports it. In the draft, every line carries its topic file name; remove them in the final version.
4. The CV is in the JD's language. Topics stay in English.

## Confidentiality

No hostnames, server names, IPs, domains or URLs of the employer, no customer names, no hosting provider name, no provider ticket numbers, no secrets, no colleagues' names (use roles: the manager, the CTO). Prices and rounded numbers are allowed. Technology names and the employer name are fine. Evidence refs (PR numbers, commit hashes, Jira keys) stay in the "Evidence (private)" section and never go into a CV.

## Git

Claude commits and pushes only when I say so.

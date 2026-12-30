# cv-agent: my career record

Personal and private. It holds what I actually did at work, so that an agent can write a CV tailored to a job description (JD), prepare interviews, and reuse what I learned in my next job. Employers: iSYBUY (DevOps, from 2026-10-05), Seqino.

## Folders

| Folder | What it holds | Who writes |
|---|---|---|
| `<employer>/inbox/` | drafts of topics, with open questions | Claude, while I work ([rules/career-capture.md](rules/career-capture.md)) or in the nightly sweep |
| `<employer>/entries/` | validated topics: the fact base | me (Claude moves a draft only when I say "accept") |
| `<employer>/playbook/` | reusable patterns by domain (infra, network, storage, containers, ci-cd, observability, databases, security) | Claude proposes, I validate |
| `cv/` | base CV and one version per JD | Claude drafts, I approve |
| `rules/` | the capture rules every session on my PCs loads | me |
| `hooks/` | the confidentiality filter Git runs on each commit | me |
| `templates/`, `scripts/`, `.claude/skills/` | topic template, nightly sweep, weekly review | — |

`<employer>` is `isybuy` or `seqino`. **The employers are independent**: never merge, copy or compare topics across
them; the same skill at both is two topics. Cross-reading happens only when I ask (see the capture rules). Only the
CV work reads both.

## The contract: never invent

1. Every CV line comes from a topic in `<employer>/entries/` (or, when I allow it, `<employer>/inbox/`). No fact without a source.
2. Topics, not events: one topic per subject, with dated events. Merge duplicates instead of adding new topics.
3. Each fact is marked **verified** (a trace exists: PR, commit, ticket, email, graph) or **recalled** (memory only). In a CV, recalled facts need my confirmation first.
4. Roles: all infra work is mine: **decided and implemented** by me, and work my manager or team approved counts as **led, implemented** (they accepted my proposal). A manager's instruction stays visible as context. Where a source credits someone else for infra work, keep that source in "Evidence (private)" with my statement, so I know what others may remember.
5. For a given JD you may propose wording a role higher. Show me the change; nothing is raised without my yes.
6. JD requirements with no evidence are reported to me as gaps, never filled.

## Weekly review

When I say "weekly review", use the `weekly-review` skill: I choose, rewrite and accept; you merge duplicates within
one employer and move only what I accept.

## Writing a CV from a JD

1. Split the JD into requirements and keywords. Search `*/entries/` of both employers (titles, `Keywords:`, `Domains:`,
   tools); on a PC where the other employer isn't checked out, read it with `git show origin/main:<path>`. Inbox
   drafts that match are shown as "not validated" and used only with my yes.
2. Show me a gap table first: requirement → topic(s) → covered / partial / gap.
3. Write the CV using the JD's vocabulary only where a topic supports it. In the draft, every line carries its topic file name; remove them in the final version.
4. The CV is in the JD's language. Topics stay in English.

## Confidentiality

No hostnames, server names, IPs, domains or URLs of the employer, no customer names, no hosting provider name, no provider ticket numbers, no secrets, no colleagues' names (use roles: the manager, the CTO). Prices and rounded numbers are allowed. Technology names and the employer name are fine. Evidence refs (PR numbers, commit hashes, Jira keys) stay in the "Evidence (private)" section and never go into a CV.

This file and the capture rules are enforced by `hooks/pre-commit` for IPs, emails, domains, secret patterns and the
words of each PC's local `~/.claude/career-denylist.txt`.

## Git

Claude commits and pushes only when I say so, except new or changed drafts in `<employer>/inbox/`, which go in
automatically as [rules/career-capture.md](rules/career-capture.md) says. Never `--no-verify`.

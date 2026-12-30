# Career capture (personal, every project on this PC)

I keep a career record in `~/cv-agent` (private). The line "Employer on this PC: X" in my user-level CLAUDE.md
names my employer here; its folder is `~/cv-agent/<employer>/` in lower case (`isybuy`, `seqino`). Its rules for
writing topics are in `~/cv-agent/CLAUDE.md`; read it before the first draft of a session.

## When to draft

Draft as soon as one of these happens in the session, and at the latest when I say the session can close:
- a **decision** is made: I choose between options, approve a design, or refuse one;
- a **problem is resolved**: the fix is verified working, however many commits or PRs it took;
- a **cause is diagnosed**, with evidence.

Not for routine work with no decision or lesson (a rerun, a restart, a typo, a dependency bump). When in doubt,
draft: I sort weekly, a CV picks by keywords later, so more input is better than less.

## How

- A **background agent** writes the draft, so the work goes on; tell me in one line ("career: drafted <topic>").
- One topic per subject. First search `<employer>/inbox/` and `<employer>/entries/` (titles, `Keywords:` lines) for
  the same subject: add a dated event to an inbox draft of that topic; for a topic already in `entries/`, write a new
  inbox draft named `<date>-addition-<entry name>` (never edit `entries/`). Otherwise create
  `<employer>/inbox/<yyyy-mm-dd>-<topic>.md` from `~/cv-agent/templates/topic.md`.
- Only facts from the session, each marked `[verified: <ref>]` or `[recalled]`; my role as `~/cv-agent/CLAUDE.md`
  says; a `Keywords:` line with the exact tools and the generic terms a job description would use.
- In English. No hostnames, IPs, domains or URLs of the employer, no customer or provider names, no colleagues'
  names (roles instead), no secrets. Rounded numbers and prices are fine. Refs (PR, commit, ticket) only under
  "Evidence (private)".

## Git

Allowed without asking, for new or changed files in `<employer>/inbox/` only:
`git -C ~/cv-agent pull --rebase --autostash`, `git add` of those files by name, commit `inbox: <topic>`, push.
Anything else in the repo waits for my yes. If the pre-commit filter refuses the commit, rewrite the draft; never
`--no-verify`. If the push fails (offline), leave the commit: the next draft pushes it.

## The other employer

Never read, copy or merge the other employer's folder on your own. Only when I ask in a session (for example
"check how I handled X at Seqino"): `git -C ~/cv-agent fetch`, then `git -C ~/cv-agent grep -i -l <keywords>
origin/main -- <other>/` and `git -C ~/cv-agent show origin/main:<path>` for the matches (it may not be checked out
on this PC). Use it for that question only. A draft for this employer may say "reused an approach from a previous
role", without the other employer's details.

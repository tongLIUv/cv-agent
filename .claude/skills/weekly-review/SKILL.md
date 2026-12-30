---
name: weekly-review
description: Weekly review of the career inbox - list the new drafts of one employer, merge duplicates within that employer, and move to entries only what I accept, in my wording. Use when I say "weekly review", "review the inbox" or "what was captured this week".
---

# Weekly review

One employer at a time (ask which one if both have new drafts). Never compare or merge across employers.

1. `git pull --rebase --autostash`. List `<employer>/inbox/` drafts changed since the last review (the last commit
   whose message starts with `entries:`), newest first: file, title, one-line summary, `Keywords:`.
2. Propose merges inside this employer only: drafts on the same subject, and `addition-<entry>` drafts with their
   entry. Show what each merge keeps; merge only after my yes.
3. Go through the drafts one by one. For each I say:
   - **accept**: I give or approve the wording ("the interesting way", as I would tell it). Write it to
     `<employer>/entries/<name>.md` with the template's structure, keep the Evidence (private) and the
     verified/recalled marks, then delete the inbox draft;
   - **keep**: it stays in the inbox, with my answers added to its open questions;
   - **drop**: delete it.
4. Ask the draft's open questions together with its decision, never as a separate list.
5. At the end, show the changes (files accepted, merged, dropped) and commit only after my yes:
   `entries: weekly review <date> (<employer>)`. The pre-commit filter must pass; never `--no-verify`.

# cv-agent

My career record: the facts behind my CVs, interview stories and the playbook I take to my next job. Private.

- Rules for the agent in this repo: [CLAUDE.md](CLAUDE.md)
- Capture rules loaded by every Claude Code session on my PCs: [rules/career-capture.md](rules/career-capture.md)
- Per employer (independent, never merged): `isybuy/` and `seqino/`, each with `inbox/` (drafts), `entries/`
  (validated) and `playbook/`. Start with [isybuy/inbox/README.md](isybuy/inbox/README.md).
- Topic template: [templates/topic.md](templates/topic.md)

## How it works

1. **While I work**, in any repo: every Claude Code session loads the capture rules and drafts decisions, resolved
   problems and diagnoses into `<employer>/inbox/`, then commits and pushes that draft alone.
2. **Every night**, `scripts/nightly-sweep.ps1` drafts what the day's sessions on that PC missed.
3. **Every week**, in this repo: "weekly review". I choose, rewrite and accept into `entries/`.
4. **For a CV**: I give the job description; Claude searches the entries of both employers by its keywords.

`hooks/pre-commit` refuses any commit with an IP, an email, a domain, a secret, or a word of the PC's local denylist.

## Setting up a PC (one per employer)

1. Clone to `~/cv-agent`, check that `git push` works, then turn on the filter: `git config core.hooksPath hooks`.
2. Keep only this employer's folder checked out (the other stays readable through Git, on request):
   `git sparse-checkout set --cone <employer> rules hooks templates scripts cv .claude`
3. Create `~/.claude/CLAUDE.md`:
   ```markdown
   # Personal: applies to every project on this PC
   Employer on this PC: <iSYBUY | Seqino>
   @~/cv-agent/rules/career-capture.md
   ```
4. In `~/.claude/settings.json`, let every session write drafts without a prompt:
   `"permissions": { "additionalDirectories": ["<home>/cv-agent"] }`
5. Create `~/.claude/career-denylist.txt`: this employer's internal names (servers, internal domains, customers,
   provider, colleagues), one per line. It never goes into the repo or to the other PC.
6. Nightly sweep (Windows): `powershell -ExecutionPolicy Bypass -File ~/cv-agent/scripts/install-nightly-sweep.ps1`.
   Log: `~/.claude/career-sweep.log`.
7. Check: a new Claude Code session in any repo answers "what's the career capture rule here?" with this employer.

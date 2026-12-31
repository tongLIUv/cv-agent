# Cutting alert-email noise without missing real alerts: one flapping monitor, inflated log counts, and a three-level notification design
Period: 2026-12-30 → 2026-12-30
Domains: observability, collaboration
Keywords: Datadog, monitors, alert fatigue, alert noise, notification routing, Terraform, multi-line log parsing, log aggregation, flapping monitor, downtime, daily digest, SRE, on-call, observability as code
Proposed role: decided — the user asked for fewer disturbing emails while keeping every useful alert, chose the approach and the digest; analysis done with an AI agent; the user approved and merged the Terraform change

## Context
The user's mailbox was filled with Datadog alert emails from the recette environment. The monitors, their notification lists and their priorities are managed in Terraform in the deployment repository.

## Events
- 2026-12-30: the user asked whether Claude could manage the noisy mails; the agent first read the mails and the monitor definition: the last 25 messages (00:51–02:29 UTC) were one monitor, "errors in the logs" (P3), cycling Triggered → Warn → Recovered for each environment × service pair, about one mail every 4 minutes [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: hypothesis "the nightly database restore causes it" tested against the logs and refuted: errors were 2–45/h by day and 3,000–28,000/h at night (mostly 23:00–02:00 UTC), driven by a nightly burst of automated test traffic; the restore runs at 00:40/00:50 and does not explain it [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: second cause: the volume was inflated about 5×: in one 3-hour window 6,535 "error" logs from the app, of which only 1,343 real PHP messages; ~80 % were single lines of multi-line debug dumps, each counted as an error because the app container had no multi-line log rule (the worker container already had one) [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the user asked whether the mailbox rule could be created through the connector: no tool creates or moves mail rules; the agent showed that the filtering belongs in Datadog anyway (the recipient is added to every monitor message in Terraform), so it can be versioned in git [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the user refused to lose useful alerts and asked for fewer disturbances plus a daily summary; the agent measured 14 days: 706 notifications, 88 % from that one monitor; the real alerts are rare (production uptime P1: 3, scheduled job failed: 3, managed service down: 2) [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: design proposed: three levels per monitor in Terraform — email now (all P1/P2 and "something is broken" monitors, with recovery), email at Alert only (error-log and CPU monitors), digest only (every Warn state and agent-side issues) — plus the multi-line log rule on the app container; if the error monitor is still noisy after a week, move it to digest only [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the user approved the solution and asked for a pull request: email only when a monitor alerts, stops sending data or recovers from either (never warnings; two noisy metric monitor groups never), thresholds and priorities unchanged, plus the multi-line log rule on the app container (checked against 23 real log lines; `terraform validate` passes) [verified: PR #74] [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: daily digest created as a scheduled cloud agent task that emails each morning at 08:30, without access to the private repository [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the user merged; the pipeline applied the monitors with Terraform and redeployed both test instances in ~3 minutes; effect on mail volume not yet measured (expected ~80 % fewer counted error logs) [verified: PR #74, commit 6b1c552, pipeline #410]

## Diagnosis and root cause
- Alert noise was one monitor, not many: 88 % of 706 notifications in 14 days [recalled: nightly sweep, Datadog data read 2026-12-30]
- The monitor counted each line of a multi-line dump as an error (~80 % of the count) and reacted to a nightly automated test run, not to the database restore [recalled: nightly sweep, Datadog logs read 2026-12-30]
- The owner of the nightly test traffic was inferred from client addresses, not confirmed [recalled]

## What was done
- Evidence-based analysis of mail volume, timing and log content before proposing any change
- Notification design with three levels; digest planned as a scheduled agent task
- Terraform change and log rule merged and applied; morning digest scheduled

## Results and numbers
- 706 notifications in 14 days, 622 (88 %) from one monitor; ~two thirds of the night mails were Warn or Recovered; ~80 % of counted "errors" were dump lines [recalled: nightly sweep]

## Tools and technologies
Datadog (monitors, log search, notification templates, downtimes), Terraform, Docker Compose log labels, Outlook connector (read-only for this purpose)

## Decisions by the user
- 2026-12-30: fix at the source in Terraform rather than hide mail in the mailbox; keep every useful alert; add a daily summary [recalled: nightly sweep, conversation of 2026-12-30]

## What the user refused or ruled out
- Losing a useful alert for the sake of silence (rejected the "email only on Alert for everything" option) [recalled: nightly sweep, conversation of 2026-12-30]

## Lessons / reusable patterns
- Count notifications per monitor before touching thresholds: the noise is usually one rule
- Test the obvious cause (the nightly restore) against timing and volume before building on it
- Check how the log pipeline counts lines before trusting an error rate
- Route by severity: immediate for what is broken, alert-only for spikes, digest for warnings

## Evidence (private)
PR #74 (branch feat/alert-routing), commit 6b1c552, pipeline #410. Datadog monitor "errors in the logs" (P3) in the monitors Terraform module; the compose file of the instance template (app container log labels)

## Open questions for the user
- Did the daily digest arrive, and how did mail and error-log volume change after the first night?
- Who owns the nightly automated test run, and could it be reduced?
- Result after one week: is the error monitor moved to digest only?

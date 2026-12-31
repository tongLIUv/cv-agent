# PHP 7 web requests silently missing from APM: tracer sender diagnosed and switched
Period: 2026-12-30 → 2026-12-30
Domains: observability, containers
Keywords: Datadog APM, dd-trace-php 1.13.0, PHP 7.4, PHP-FPM, sidecar trace sender, background sender, Datadog agent, Docker Compose, distributed tracing, silent failure, troubleshooting, root cause analysis, observability
Proposed role: led, implemented — the user asked why the instance was not traced, ran every diagnostic block on the server, approved the pull request and asked to fix tracing before the next load runs; diagnosis and change written with an AI agent

## Context
Two instances with the same repository setup ran on the same server: the PHP 8.4 one produced web traces (~290k spans), the PHP 7.4 one none. Per-request timing was therefore missing for the load tests.

## Events
- 2026-12-30: repository setup compared and found identical for both PHP versions, so the difference was on the server [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: controlled test: 5 requests to each instance, then the agent's receiver statistics: only PHP 8.4 traces arrived, although all requests returned 200 [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: tracer settings compared: identical except the sidecar trace sender, on for PHP 8.4 and off for PHP 7.4; tracer diagnostics reported no error [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: proven without any deployment: two one-off PHP calls in the running container, one per sender; only the sidecar trace reached Datadog [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: fix proposed as one environment variable in the instance compose template (no image rebuild, no effect on PHP 8); the user answered "yes open the PR" [verified: PR #75] [recalled: nightly sweep, conversation of 2026-12-30]
- 2026-12-30: the user asked whether tracing should be fixed before the next load runs, and it was agreed to do that first [recalled: nightly sweep, conversation of 2026-12-30]

## Diagnosis and root cause
- On PHP 7.4 the tracer's default background sender delivered nothing, with no error logged; the sidecar sender works [recalled: nightly sweep]
- Likely mechanism (sender thread lost when FPM forks its workers) is a hypothesis, not proven [recalled]

## What was done
- Read-only comparison of the two containers, traffic test, in-container proof of each sender, one-line configuration change in a pull request

## Results and numbers
- PHP 7.4 instance: zero web traces before; result after merge not yet seen [recalled]

## Tools and technologies
Datadog APM and agent status, dd-trace-php, PHP-FPM, Docker (`docker exec`), Docker Compose

## Decisions by the user
- 2026-12-30: open the pull request; fix tracing before the next load runs [recalled: nightly sweep, conversation of 2026-12-30]

## What the user refused or ruled out
- none recorded

## Lessons / reusable patterns
- "Enabled, diagnostics passed" does not mean traces arrive: check at the receiver
- Compare a working and a broken twin setting by setting, then prove the fix inside the running container before changing the repository

## Evidence (private)
PR #75 (branch fix/php7-apm-sidecar); DD_TRACE_SIDECAR_TRACE_SENDER in the instance compose template

## Open questions for the user
- Was PR #75 merged, and do web traces of the PHP 7 instance now appear?

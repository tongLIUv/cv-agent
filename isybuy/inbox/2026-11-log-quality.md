# Log quality: correct status, structure and coverage for a legacy PHP stack in Datadog
Period: 2026-10-15 → 2026-11-26
Domains: observability, containers
Proposed role: led, implemented — part of wiring the environments into Datadog (manager's instruction of 17/11, see log-volume-cost); the user set the quality bar (well categorised, nothing missing, no developer code change), chose what to drop and what to keep, and asked for a pipeline of their own instead of reusing the existing one; implementation written with an AI agent

## Context
Once the Datadog agent ran on the recette server, the logs were noisy and mislabelled: the agent gives stdout logs "info" and stderr logs "error", while PHP, PHP-FPM, nginx and the cron runner write almost everything on stderr. Errors were hidden among false errors, and some real failures (Traefik rejections, Symfony errors written to files) never reached Datadog.

## Events
- 2026-10-15: early opinion of the user on application logs, before any Datadog work: "faut bien gérer les exception dans app sinon les logs sont compliqué" (opinion, no decision) [verified: Teams 15/10]; in the same chat the user asked how production errors are found, said a full monitoring stack was too heavy for the current servers ("ils prennent trop de resources"), asked whether a dashboard with search and time filters would be enough, and concluded "il y a plus de travail du coté dev que infra" [verified: Teams 15/10 with a senior developer]
- 2026-11-17: cron runner's routine lines (a job every minute) were ~85 % of the server's logs, ~33k lines/day; the user: "I agree to add the filter, but i just don't want to miss the useful information" → only routine lines of that one job dropped at the agent, failures and other jobs kept; replayed on ~34k real lines [verified: a321af7, 6b81eda, PR #17] [recalled: transcript 2026-11-17]
- 2026-11-17: cron runner with split logs: info to stdout, warnings and errors to stderr, so "error" means a failed job [verified: 4352a57, PR #18]
- 2026-11-18: the user declined to reuse the organisation's existing log pipeline — "i don't want to reuse the current stuff actually because i need use terraform to deploy it and i think we can do something better than the current one" [recalled: transcript 2026-11-18]
- 2026-11-18: agent's own logs kept at warn level; multi-line worker messages sent as one log with their stack trace; disk series tagged by role [verified: d267fb3, 8dc9741, e329acc, PR #20]
- 2026-11-19: disk check reported 17 series (one per container filesystem, new IDs at each deploy) instead of 5 → anchored to the 5 watched disks, so a full disk gives one alert, not 12 [verified: b287cdb, PR #21]
- 2026-11-19: "i'd like to have our pipeline which is more meaningful and easier to maintain than the current one" → Terraform log pipeline reading the level written in each line (Monolog, Symfony console blocks, PHP errors, PHP-FPM, nginx, cron runner and the job output inside it) through an explicit table, HTTP status for web lines, standard attribute names; nothing dropped [verified: af4aaeb, PR #22] [recalled: transcript 2026-11-19]
- 2026-11-26: while analysing QA failures: "is it possible that we collect only the failure one on traefik, and i agree to add the duration for the performance monitoring"; "the goal is that the logs are well categorized and i don't want the wrong categorie or missing logs" → Traefik access log for 400–599 only, request durations in nginx and PHP-FPM logs, Symfony errors sent to the container output by a config file added in the image (no developer code change); Traefik logs given their own source and JSON format so their status is right [verified: 0499626, 79bd7fd, 788d734, PR #33, 4da1e19, PR #34] [recalled: transcript 2026-11-26, memory note logging-gaps]

## Diagnosis and root cause
- False errors: stream-based status (stderr = error) on processes that write everything to stderr [verified: PR #22]
- Hidden errors: a CRITICAL printed by a cron job wrapped as `level=info` by the cron runner [verified: PR #22]
- Datadog's status remapper reads words by first letters (CAUTION → critical, Deprecated → debug), hence an explicit mapping table [verified: PR #22]
- Missing logs: Symfony writes errors to a file the agent does not read; a symlink to stderr does not work because PHP resolves links itself (tested) [recalled: memory note logging-gaps]

## What was done
- Agent-side filters for pure noise only (routine cron lines, successful healthchecks)
- Terraform log pipeline: grok parsing, level → status table, standard attributes (level, logger, HTTP method/URL/status, client IP, cron command)
- Coverage fixes: Traefik failures, durations, Symfony errors, multi-line traces

## Results and numbers
- ~33k routine lines/day removed (~85 % of the server's logs) [verified: PR #17]
- ~1,700 false "errors"/day on recette reclassified [verified: PR #22]
- Disk series 17 → 5 [verified: PR #21]

## Tools and technologies
Datadog agent (autodiscovery log rules, multi-line), Datadog log pipelines (grok, status remapper, category processor), Terraform, supercronic, Monolog/Symfony, PHP-FPM, nginx, Traefik JSON logs

## Decisions by the user
- 2026-11-17: filter routine lines but lose no useful information (quote above)
- 2026-11-18: own pipeline in Terraform rather than reuse (quote above)
- 2026-11-18: "middle way" for deprecations: kept, as info, never dropped [recalled: memory note datadog-decisions]
- 2026-11-19: disks: only the 5 whole-disk series; per-instance data size on standby [recalled: memory note datadog-decisions]
- 2026-11-26: Traefik failures only, durations added, no developer change (quotes above)

## What the user refused or ruled out
- Reusing the organisation's existing hand-made pipeline [recalled: transcript 2026-11-18]
- Changes in the developers' code to fix logging [recalled: memory note logging-gaps]
- Dropping deprecation logs entirely [recalled: memory note datadog-decisions]

## Lessons / reusable patterns
- Status must come from the level written in the line, not from the stream
- Drop only lines proven to be pure routine, replayed on real data first
- Fix log coverage in the platform layer (image config, sidecar formats), not in application code
- Anchor disk filters to avoid per-container series that multiply alerts

## Evidence (private)
Commits a321af7, 6b81eda, 4352a57, d267fb3, 8dc9741, e329acc, b287cdb, af4aaeb, 0499626, 79bd7fd, 788d734, 4da1e19; PR #17, #18, #20, #21, #22, #33, #34; Jira IDT-17589

## Open questions for the user
- Are monitors or widgets on request duration planned (memory lists it as open)?
- The legacy trace log file: was its volume checked?

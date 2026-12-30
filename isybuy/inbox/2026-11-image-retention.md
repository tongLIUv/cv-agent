# Image retention on the server and in the container registry
Period: 2026-11-18 → 2026-12-17
Domains: containers, storage, cost, ci-cd
Proposed role: led, implemented — infra decisions within the user's authority (role rule), delivered in the deployment repository; the user asked for the retention rules, set the 24 h rollback window and dropped the registry script as not worth its cost; code written with an AI agent

## Context
Every push deploys new application images on the recette server, and every build pushes a new tag to the Bitbucket Packages registry. Nothing removed old images, so both the server's image disk and the registry kept growing.

## Events
- 2026-11-18: the user asked about a retention policy for the server images; measurement: the containerd image disk grew ~4 GB per day (32 of 50 GB used, 24.7 GB reclaimable) [recalled: memory note image-cleanup-decision, transcript 2026-11-18]
- 2026-11-18: rule implemented: after a successful deployment only, remove our images no container uses, except those replaced less than 24 h ago (instant rollback); older rollbacks pull from the registry; the disk monitor (80 % / 90 %) is the safety net [verified: 40da5ee, PR #20] [recalled: memory note image-cleanup-decision]
- 2026-11-24: the user asked about a delete policy for the registry [recalled: transcript 2026-11-24]
- 2026-12-15: the user asked for a registry cleanup keeping the last 7 deployed images per instance; blocker: Bitbucket Packages has no delete or list API (feature requests BCLOUD-24280 and BCLOUD-23954, no date) [recalled: memory note image-cleanup-decision]
- 2026-12-17: registry measured from pipeline push logs: 147 tags, ~43 GiB, ~1 GiB more per working day; a script printing what to delete was written, then removed on the user's decision; manual monthly rule documented instead [verified: a0d2643, d6dd8d8, 81c560f, PR #52]
- 2026-12-17: deployment history rewritten as one block per deployment per instance, which the cleanup reads to protect the images in use [verified: ed9ac5b, PR #52]

## Diagnosis and root cause
- Images only reach the server through deploy pulls (builds run on cloud runners), so a post-deploy cleanup covers all growth [recalled: memory note image-cleanup-decision]
- Registry: no API to delete tags; in the UI "delete package" removes every tag, current ones included, so only tags may be deleted [verified: PR #52 description] [recalled: memory note image-cleanup-decision]

## What was done
- `prune_images` after each successful deployment, configurable retention (24 h) per server
- Per-instance deployment history (code commit, image tag and id for app, config and front)
- README procedure: monthly, list images running on each server, delete in the registry UI the tags older than 2 weeks except those

## Results and numbers
- Server image disk growth (~4 GB/day) capped by the 24 h rule [recalled: memory note image-cleanup-decision]
- Registry: 147 tags, ~43 GiB, estimated ~$15/month — judged too small to justify tooling [recalled: memory note image-cleanup-decision]

## Tools and technologies
Docker / containerd image store, Bitbucket Packages registry, Bitbucket Pipelines, shell, Datadog disk monitor

## Decisions by the user
- 2026-11-18: keep the previous image about one day for an instant rollback; predictable rule, not a percentage-based cleanup [recalled: memory note image-cleanup-decision]
- 2026-12-17: registry script "very complicated for nothing" → removed, manual monthly cleanup [recalled: memory note image-cleanup-decision]

## What the user refused or ruled out
- A percentage-of-disk cleanup [recalled: memory note image-cleanup-decision]
- A registry cleanup script whose effort exceeded its savings [recalled: memory note image-cleanup-decision]

## Lessons / reusable patterns
- Clean images after a successful deploy only, never after a failed one
- Keep a short local rollback window; rely on the registry for older versions
- Match tooling effort to the cost it saves; a documented manual rule can be the right answer

## Evidence (private)
Commits 40da5ee, a0d2643, d6dd8d8, ed9ac5b, 81c560f; PR #20, #52; vendor feature requests BCLOUD-24280, BCLOUD-23954

## Open questions for the user
- Has the monthly registry cleanup been done once? How much space did it free?

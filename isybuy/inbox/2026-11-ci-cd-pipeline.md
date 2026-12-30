# CI/CD: image builds and automatic deployments across three repositories
Period: 2026-11-02 → 2026-12-17
Domains: ci-cd, containers, collaboration
Proposed role: led, implemented — work done within the manager's instruction of 16/10 (the existing repositories' pipelines generate the images, see Context) and the 10/11 "CI build and deployment strategy" milestone of the user's plan approved on 28/10; the manager provided the tokens the user asked for; the user set the goals (what triggers what, tag naming, "the alive one is always the latest"), wrote the trigger commits in the application and front repositories and approved each pipeline change; most pipeline code in the deployment repo was written with an AI agent

## Context
The main PHP application, its Angular front and the deployment repository live in separate Bitbucket repositories. Before November, test environments were updated by hand. The goal was that a push on a tracked branch builds an immutable image and deploys it on the recette server without anyone acting, and that a merge in the deployment repo redeploys exactly what it changed.

Instruction from the manager (16/10): work from a new dedicated repository and only change the existing repositories' pipelines so they generate the images automatically [verified: Teams 16/10 with manager].

## Events
- 2026-11-02: first pipelines in the deployment repo: images built on main when their files change; changed images built on pull requests without pushing [verified: 0c5b6ca, d557351, 2a36945, PR #1–#3, authored by the user]
- 2026-11-02: the user asked the manager for admin rights on the application repository so the deployment repo's pipeline could read it, offering alternatives [verified: Teams 02/11 with manager]
- 2026-11-02: runner vs. calling an HTTP endpoint on the server compared (cost, plan); self-hosted runner chosen by the user [recalled: transcript 2026-11-02] [recalled: user statement 2026-12-28]
- 2026-11-03: build with Bitbucket's own Docker client; a failed config build traced to that client (20.10.24) ignoring a re-include in the .dockerignore, fixed and tested with clients 20.10 and 29.8 [verified: f971616, 1af5ecd, PR #4, #6]
- 2026-11-05: one PHP 7 and one PHP 8 application image, each tagged with the PHP version and the code commit [verified: c3e866d] — user: "for php8 branch i'd like have php8 + the commit, for the rc branch that should be php7 + commit" [recalled: transcript 2026-11-05]
- 2026-11-10: the user asked the manager for a deployment-repo token as a pipeline variable in the application repository [verified: Teams 10/11 with manager]
- 2026-11-10/12: cross-repo triggers: a push to the PHP 7 release branch or to the PHP 8 branch of the application repo starts the build-and-deploy pipeline in the deployment repo [verified: application repo 0e808e31a9 (PR #11141) and 205252533c (PR #11148), both authored by the user; deployment repo 0dd4c9a, 5632200]
- 2026-11-13: the user asked the manager for a token in the front repository to trigger the deployment pipeline [verified: Teams 13/11 with manager]
- 2026-11-13: same trigger for the Angular front repository, one front image per instance [verified: front repo 1a23dd7a, authored by the user, merged 2026-11-16; deployment repo 447a2b9, ddecc70]
- 2026-11-13: a refactor merging the two image scripts into one (PR #14) was declined by the user's decision [recalled: user statement 2026-12-28]; reason not recorded [verified: PR #14 DECLINED]
- 2026-11-18: one Bitbucket deployment environment per front, so an app deploy no longer locks the front deploy of the same instance [verified: 63cff79, PR #19]
- 2026-11-18: superseded build runs stop themselves before deploying (deploy-gate, Pipelines API token with write scope only), after two pipelines had halted on an environment lock; main now redeploys on the recette server only what a merge changed (infra, each instance, each front) [verified: 4507d85, 1d7da04, PR #20]
- 2026-11-18: one artifact file per image recipe so a run building several images hands each deployment its own [verified: 987be1e, PR #20]
- 2026-12-15: manual datadog-apply pipeline for a merge whose apply did not run [verified: ecef916, PR #48]
- 2026-12-17: deployment history: one file per instance, one block per deployment with the whole instance state [verified: ed9ac5b, PR #52]
- 2026-12-17: rule recorded for a possible merge of back and front repositories: the changed part decides what is built and deployed [recalled: memory note monorepo-build-rule]

## Diagnosis and root cause
- Halted pipelines: an older run reached its deployment step after a newer one and waited forever on the deployment environment lock → the run checks "still the latest commit of the branch?" before and after the build and stops its own pipeline through the API [verified: PR #20 description]
- Config image built empty: old Docker client in Bitbucket's build service did not honour a `!` re-include in .dockerignore [verified: PR #6 description]

## What was done
- Pipelines: PR build-only checks; main builds + deploys what changed; custom pipelines per image recipe (app/front × PHP 7/PHP 8) called by the other repos; manual infra and config pipelines
- Immutable tags: `php7|php8-<code commit>-<deployment-repo commit>`, a published tag is never rebuilt
- Builds on cloud runners; only deployment steps on the self-hosted runner of the recette server
- Smoke test as the last step of each deployment (see the smoke test topic)

## Results and numbers
- From 2026-11-12, both test instances redeploy automatically on every push to their branch; fronts from 2026-11-16 [recalled: memory note recette-instances-state] [verified: trigger commits above]
- Pipeline file ~65 lines shorter in the declined refactor (not merged) [verified: PR #14]

## Tools and technologies
Bitbucket Pipelines (cloud + self-hosted Linux shell runner, custom pipelines, deployment environments, Pipelines REST API), Docker build, shell scripts, Git

## Decisions by the user
- 2026-11-02: self-hosted runner on the recette server rather than an HTTP endpoint (compared on cost and plan) [recalled: transcript 2026-11-02] — decided by the user [recalled: user statement 2026-12-28]
- 2026-11-13: single-script refactor (PR #14) not merged, reason not recorded [verified: PR #14 DECLINED] — decided by the user [recalled: user statement 2026-12-28]
- 2026-11-05: tag scheme php7/php8 + commit (quote above) [recalled: transcript 2026-11-05]
- 2026-11-09: "i'd like that ibat solution trigger it" (the app repo triggers the deployment repo) [recalled: transcript 2026-11-09]
- 2026-11-12: "let's automatic the deployment" [recalled: transcript 2026-11-12]
- 2026-11-12: front deployment through the same runner — "i'd like to use the runner as ibat config" [recalled: transcript 2026-11-12]
- 2026-11-23: "the most important i'd like that the alive one is always the latest config and the latest code" [recalled: transcript 2026-11-23]

## What the user refused or ruled out
- The single-script refactor (PR #14) was not merged; the reason is not recorded [verified: PR #14 DECLINED]; the user's decision [recalled: user statement 2026-12-28]

## Lessons / reusable patterns
- Make deploy steps idempotent and let a superseded run stop itself instead of queueing on an environment lock
- Map "what changed" to "what to deploy" explicitly, per path
- One deployment environment per deployable unit, so locks do not block unrelated deploys
- Cross-repo trigger: the source repo only sends version variables; build and deployment logic stays in one place

## Evidence (private)
Deployment repo commits 0c5b6ca, d557351, 2a36945, f971616, 1af5ecd, c3e866d, 0dd4c9a, 5632200, 447a2b9, ddecc70, 63cff79, 987be1e, 4507d85, 1d7da04, ecef916, ed9ac5b; PR #1–#6, #14 (declined), #19, #20, #48, #52. Application repo 0e808e31a9 (PR #11141), 205252533c (PR #11148), IDT-16092. Front repo 1a23dd7a (PR #154, #155), IDT-17531.

## Open questions for the user
- How many deployments ran automatically by end of December (a number for the CV)?

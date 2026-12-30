# Reviewing a container fix for a missing temporary folder, adding a smoke check, and proving the fix from Datadog
Period: 2026-12-29 → 2026-12-29
Domains: containers, ci-cd, observability
Keywords: Docker, Dockerfile, multi-stage image, PHP-FPM, www-data, Bitbucket Pipelines, smoke test, pull request review, Datadog logs, root cause analysis, deployment verification, CI/CD, observability
Proposed role: contributed, implemented — a colleague opened the pull request for the PHP 8 image; the user reviewed it, had the same gap found in the PHP 7 image, asked for a smoke check in the same pull request and verified the result in production-like logs; review and check written with an AI agent

## Context
The mobile sync scripts of the application build a temporary SQLite file in a folder whose path is hard-coded in every platform file. On the new Docker platform the parent folder did not exist, so the scripts failed at their first `mkdir` and answered nothing. The errors were visible in Datadog on the PHP 8 test instance.

## Events
- 2026-12-29: pull request reviewed: the PHP 8 image now creates the folder, owned by the web user; the agent checked in the application code that all platform files use that path on both branches, that neither entrypoint replaces them, and that the change is placed in the right build stage [verified: PR #71] [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: the same gap found in the PHP 7 image (nothing creates the parent folder, and the base image does not have it); the user asked "does it fit our infra, any persistence problem?" → answered with the code: the file is created, compressed, sent and deleted within one request, there is one app container per instance, names are random, and a volume would be worse (the persistent tmp volume would accumulate leftovers) [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: the user asked for a smoke check in the same pull request: a write as the web user in the app container, next to the existing tmp-folder check; it would fail the PHP 7 deployment until the PHP 7 image was fixed [verified: commit f920791, PR #71]
- 2026-12-29: when the user said a colleague saw no error on PHP 7, Datadog was queried: the PHP 7 instance logs fine (~259k web logs in 30 days) but had received zero requests to the mobile sync path, so the bug was latent, not absent; the colleague then added the same line to the PHP 7 image [verified: commit bf74ecd, PR #71]
- 2026-12-29: after the merge the user asked in Datadog why "the fix doesn't fix it": timeline built minute by minute — syncs at 15:55–15:59 hit the old container while the merge pipeline (~20 min of image builds) was still running; 11 errors, all carrying the old image version; after redeploy the smoke check passed on both instances (27 passed, 0 failed) and the script ran to the end (5.9 KB answer instead of 31 bytes) [verified: pipelines #395, #397, #399] [recalled: nightly sweep, conversation of 2026-12-29]
- 2026-12-29: one application bug found along the way (a missing dot in an unlink call leaves the compressed file behind), logged only, and left to the developers [recalled: nightly sweep, conversation of 2026-12-29]

## Diagnosis and root cause
- The hard-coded temp path points to a folder that existed on the old servers but not in the image; `mkdir` without recursion fails on the missing parent, and the script stops before answering [verified: PR #71]
- Errors after the merge came from the old image: "merged" is not "deployed" [verified: pipeline #397, Datadog timeline]
- No error on PHP 7 only because the mobile app never called that instance [verified: Datadog 30-day search]

## What was done
- Review of a colleague's image fix against the application code
- Smoke check for the folder, run on every deployment of both instances
- Datadog log timeline proving the fix after deployment

## Results and numbers
- Smoke test 26 → 27 checks, all passing on both instances after the deployment [verified: pipelines #397, #399]
- 11 errors before the deployment, 0 after; script answer 31 bytes → 5,911 bytes [verified: Datadog logs 2026-12-29]

## Tools and technologies
Docker, Dockerfile, PHP-FPM, Bitbucket Pipelines, shell smoke test, Datadog logs, git worktree

## Decisions by the user
- 2026-12-29: add the smoke check to the same pull request; fix the PHP 7 image in that pull request rather than later [recalled: nightly sweep, conversation of 2026-12-29]

## What the user refused or ruled out
- A shared volume for the temporary folder (leftovers would pile up across deployments) [recalled: nightly sweep, conversation of 2026-12-29]

## Lessons / reusable patterns
- A new check that fails on the sibling image proves the sibling has the same gap before anyone hits it
- Absence of errors on an instance is only evidence if the instance receives that traffic: check the request count first
- After a merge, compare the error timestamps with the deployment time and the image version in the log before saying a fix does not work
- Per-request temporary files belong in the container layer, not on a persistent volume

## Evidence (private)
PR #71 (commits bf74ecd by a colleague, f920791); pipelines #395 (PR), #397 (merge), #399; the colleague's PHP 8 commit is the origin of the fix, the user's contribution is the review, the PHP 7 finding, the smoke check and the verification

## Open questions for the user
- Was the PHP 7 gap first spotted by you in the review, or only after the smoke check?
- Was a real sync from the mobile app on the test instance finally seen working?

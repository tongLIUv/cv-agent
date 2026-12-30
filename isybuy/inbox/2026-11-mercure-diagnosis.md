# Diagnosing real-time push (Mercure) failures on the new environment
Period: 2026-11-10 → 2026-11-17
Domains: network, security, collaboration
Proposed role: led, implemented — infra diagnosis and fix within the user's authority (role rule); the user drove the diagnosis (questioned the proxy hypothesis, suspected the key mismatch themselves), changed the hub settings, chose the temporary workaround and had a developer ticket written for the real fix; checks written with an AI agent

## Context
The application uses a Mercure hub hosted by a managed-service provider for live updates (exports, imports, exchange rates in the Vue pages; notifications in the Angular front). On the new recette server the smoke test's Mercure checks failed on every deployment, so every deployment step showed as failed although the instances ran. In October the hosting provider had warned that SSE (Mercure's transport) may need a longer idle timeout on its load balancer [verified: provider ticket answer 29/10].

## Events
- 2026-11-12: first hypothesis: the hosting provider's proxy URL filter blocks the managed-service domain; the user asked the provider to open it [recalled: memory note recette-instances-state]; request sent 12/11, closed by the provider 18/11, answer not read [verified: provider ticket 12/11–18/11]
- 2026-11-16: smoke test: "published (200) but not received by the subscriber"; the user asked why it always failed and how publisher and subscriber are used in the application [recalled: transcript 2026-11-16]
- 2026-11-16: finding: the hub was reachable; the causes were hub settings. The user enabled anonymous subscribers (used by the Vue pages) [recalled: memory note recette-instances-state]
- 2026-11-16: the user's own hypothesis — "is it possible that we mistook the the mercure jwt secret ? we need subscriber secret instead of publish secret ?" — confirmed: the application signs subscriber tokens with the publisher secret, while the hub's subscriber key differed [recalled: transcript 2026-11-16, memory note recette-instances-state]
- 2026-11-16: smoke test rewritten to check both ways the application subscribes (anonymous and with a token) and to name the hub setting at fault; the token check commented out until the keys match — user: "for the anglular front, please commented for instant and reactivate next time" [verified: 832afaf, PR #15] [recalled: transcript 2026-11-16]
- 2026-11-17: the user set the hub's subscriber key equal to the publisher key by hand as a workaround, and had a Jira ticket written for the developers — user: "say that i modify the subscriber key which is the same as pulisher key manuellely which is not recommended by mercure for the security reasons, so the solution is that we add a separate variable for this" [recalled: transcript 2026-11-17, memory note recette-instances-state] [verified: Jira key IDT-17599 recorded in memory]

## Diagnosis and root cause
- Two hub settings, not the network: anonymous subscribers refused, and subscriber key ≠ the secret the application uses to sign subscriber tokens [recalled: memory note recette-instances-state]
- The proxy block was a partial red herring: the public URL check went through the proxy and answered [recalled: transcript 2026-11-16 paste]

## What was done
- Hub settings changed by the user; smoke test made precise (one round trip per subscribe mode, error message names the setting)
- Workaround (equal keys) documented as such; code fix (separate subscriber secret variable) handed to developers

## Results and numbers
- Mercure checks pass on the anonymous path from 2026-11-16 [recalled: memory note recette-instances-state]

## Tools and technologies
Mercure hub (managed), JWT, Vue and Angular front ends, Symfony, smoke test shell script, Jira

## Decisions by the user
- 2026-11-16: enable anonymous subscribers; comment the token check and reactivate later (quote above)
- 2026-11-17: equal keys as a temporary workaround, separate variable as the real fix (quote above)

## What the user refused or ruled out
- Leaving the deployment pipeline red because of a known external setting [recalled: transcript 2026-11-16]

## Lessons / reusable patterns
- Reproduce the exact way each client subscribes before blaming the network
- Make test failures name the probable setting at fault
- When a workaround weakens security, say so in the ticket and ask for the proper fix

## Evidence (private)
Commit 832afaf; PR #15; Jira IDT-17599

## Open questions for the user
- Has the separate subscriber secret (IDT-17599) been implemented, and the token check reactivated?
- Did the same key mismatch exist on production?

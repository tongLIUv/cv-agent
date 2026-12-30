# Network flows of a test server behind a hosting provider's load balancer and proxy
Period: 2026-10-26 → 2026-11-18
Domains: network, security, collaboration
Proposed role: led, implemented — the user's requests and solutions, accepted by the manager (host names 05/11, mail-catcher password solution 06/11) and carried out by the user; the user ran the exchanges with the hosting provider (requests, follow-ups in French; the provider tickets of 26/10 to 12/11 were sent by the user), ran the connectivity tests on the server and chose the solutions; technical analysis and message drafts with an AI agent

## Context
The recette server sits in a provider network: inbound traffic arrives through the provider's load balancer (one virtual server, "VS", per port), outbound HTTPS goes through a filtering proxy that inspects TLS. The new Docker setup needed public names for two test instances, the partner SFTP and a mail catcher; outbound calls to managed services (Redis, RabbitMQ, Mercure, AI service), payment and CRM APIs; and SFTP traffic between containers.

## Events
- 2026-10-26 (opened before, in progress on 26/10): the user asked the provider to validate the target architecture "DNS → load balancer [of the provider] → reverse proxy sur la VM → plateforme Docker", with six questions (Host header, TLS and wildcard certificate, backend port, X-Forwarded headers, upload size / timeouts / health check / server-sent events for the real-time hub, intervention needed per new platform) [verified: provider notifications 26/10]
- 2026-10-27: provider answer: one load balancer can serve many names, TLS offloaded on the load balancer by default, wildcard certificate possible, no extra opening needed from the load balancer to the server, X-Forwarded headers available, SSE may need a longer idle timeout, no intervention per platform depending on the certificate policy [verified: provider notification 27/10]
- 2026-10-29: the user followed up with concrete requests [verified: provider ticket 29/10]
- 2026-11-02: first request for the recette server: HTTPS on the load balancer to the server's port 80 with X-Forwarded headers, wildcard certificate, partner SFTP on TCP 40000, outbound proxy allow-list for the managed-service provider and the application's partner API sandboxes (Docker kernel settings and the legacy cleanup were in the same request, see server-preparation) [verified: provider ticket 02/11]
- 2026-11-05: proxy allow-list request closed by the provider [verified: provider ticket 05/11]
- 2026-11-05: day-one requests to the provider: DNS A records of the new names to the load balancer; IP request dropped — user: "Delete the IP request, presume that the certificate is wildcard, if not the case ask them to tell us"; health check — user: "ask them if they check, if yes how, if we can chosse, just propose the easiest one" [recalled: transcript 2026-11-05]
- 2026-11-05: DNS records created by the provider; the partner SFTP port (TCP 40000) turned out to need a new VS, billed separately through the service manager [recalled: transcript 2026-11-05 and 2026-11-09, provider replies pasted by the user]
- 2026-11-06: mail catcher: the user did not want it public without a password; the manager required access from outside with at least a password file (.htaccess); the user proposed Traefik basic auth and a dedicated host name; manager: "oui pour l'url… ok pour traefik qui gère le mdp" [verified: Teams 06/11 with manager]
- 2026-11-09: the manager provided the proxy variables for cURL [verified: Teams 09/11 with manager]
- 2026-11-09: names served by Traefik behind the existing HTTPS VS (SFTP web admin, mail catcher behind a password); day-one provider requests added to the runbook [verified: 6ad30cd, c8938d1, 61f2aca, PR #13]
- 2026-11-09/10: the server could not reach its own public names directly; tests through the provider proxy returned answers (the user ran a curl loop on the server) [recalled: transcript 2026-11-10 paste] [verified: 08c7e02 commit message]
- 2026-11-10: all outbound HTTP(S) of the instances sent through the proxy (http_proxy/https_proxy so cURL and the Symfony HTTP client use it, not only the code written for the old variable); SFTP between the app and SFTPGo kept inside the server with a Docker network alias, so no new TCP flow is needed for internal transfers [verified: 08c7e02, b6990c1] — user: "okay let's use this method, and make the necessary changes for containers" [recalled: transcript 2026-11-10]
- 2026-11-10: the user asked to check that the alias matched the instance configuration and that there was no conflict between the shared and per-instance networks [recalled: transcript 2026-11-10]
- 2026-11-12: managed-service hosts blocked by the proxy's URL filter; user to the provider: allow all hosts "because we will deploy them progressively and it's harmless for this test envrionment, if it's not possible, ask them to allow all [managed-service and company] domains" [recalled: transcript 2026-11-12] [verified: 9cb9e57]; in the provider ticket the user asked to allow all HTTPS (443) destinations for the server: "Une liste fermée nous obligerait à vous solliciter à chaque nouvelle instance" [verified: provider ticket 12/11]
- 2026-11-12: DNS and load-balancer request rewritten by the user: "Sans retour de votre part concernant le serveur Debian 13, nous continuons à travailler sur notre serveur existant"; the PHP 8 test instance's public name moved from a company domain to the product domain; HTTPS on the load balancer to port 80, wildcard certificate or Let's Encrypt, SFTP TCP 40000; Docker and proxy in separate tickets; closed 13/11; the first request of 02/11 closed at the user's request [verified: provider tickets 12/11–13/11]
- 2026-11-12..18: request to open proxy flows to the managed Mercure and AI orchestration hosts; awaiting response, then closed 18/11 (answer not read) [verified: provider ticket 12/11–18/11]
- 2026-11-16: monitoring flows (Datadog intake) tested through the proxy before asking anything — user: "if not necessairy i prefer not asking just for confirming since we have already known the flux is open" [recalled: transcript 2026-11-16]
- 2026-11-09: Docker daemon pulls from Docker Hub directly, so the daemon proxy configuration was dropped [verified: 7fa0e08]

## Diagnosis and root cause
- No hairpin: a host behind the load balancer cannot reach its own public address; the proxy can, so outbound calls to its own names go through the proxy, and container-to-container SFTP uses a network alias [verified: 08c7e02, b6990c1]
- Mercure/AI failures first looked like proxy blocks; part was a URL-filter block on the managed-service domain, part were hub settings (see the Mercure topic) [recalled: memory note recette-instances-state]

## What was done
- Inbound: DNS + Traefik host routing behind the provider's HTTPS VS; separate VS needed for partner SFTP
- Outbound: proxy variables injected in every container with a narrow no_proxy; network alias for internal SFTP
- Requests to the provider written and followed by the user (architecture validation, load balancer and DNS, proxy allow-list, open HTTPS, proxy flows); connectivity tests from the server
- Mail catcher published behind Traefik basic auth (manager's requirement: reachable from outside, password-protected)

## Results and numbers
- Public names live on 2026-11-05 (DNS), instances reachable from 2026-11-11/12 [recalled: memory note recette-instances-state] — note: the DNS and load-balancer ticket was rewritten on 12/11 and closed on 13/11 [verified: provider tickets], see open questions

## Tools and technologies
Load balancer / virtual servers, DNS, TLS wildcard certificate, HTTP(S) forward proxy with TLS inspection, Traefik, Docker networks and aliases, curl, SFTPGo

## Decisions by the user
- 2026-10-29: asked the provider to validate the whole inbound chain before building it [verified: provider ticket 29/10]
- 2026-11-06: no public mail catcher without a password; Traefik basic auth and a dedicated host name, accepted by the manager [verified: Teams 06/11 with manager]
- 2026-11-12: public name on the product domain rather than the company domain [verified: provider ticket 12/11]
- 2026-11-05: drop the dedicated IP, assume a wildcard certificate; let the provider propose the simplest health check (quotes above)
- 2026-11-10: proxy for outbound + alias for internal SFTP (quote above)
- 2026-11-12: "all the https should passe by [the proxy]" [recalled: transcript 2026-11-12]
- 2026-11-12: ask for an open URL filter / all HTTPS destinations on the test environment (quotes above) [verified: provider ticket 12/11]
- 2026-11-16: no confirmation request to the provider when a test already proves the flow (quote above)

## What the user refused or ruled out
- A dedicated public IP [recalled: transcript 2026-11-05]
- A closed allow-list that needs a new provider request for each new instance [verified: provider ticket 12/11]
- A public mail catcher without a password [verified: Teams 06/11 with manager]
- New TCP flows for internal SFTP transfers [recalled: transcript 2026-11-10]
- Unneeded requests to the provider (slow turnaround) [recalled: transcript 2026-11-16]

## Lessons / reusable patterns
- Behind a load balancer, check hairpin first; use the proxy or internal aliases for self-calls
- Set http_proxy/https_proxy for every HTTP client, not only the app-specific variable, and keep no_proxy narrow
- Test a flow before asking the network team; ask only for what tests prove is blocked

## Evidence (private)
Commits 6ad30cd, c8938d1, 61f2aca, 7fa0e08, 08c7e02, b6990c1, 9cb9e57; PR #13; provider tickets of 29/10, 02/11, 05/11, 12/11 (×2, closed 13/11 and 18/11); Teams with manager 06/11, 09/11

## Open questions for the user
- Was the partner SFTP VS (TCP 40000) finally ordered, and at what cost?
- Did the provider open all HTTPS destinations (asked 12/11), or only the listed domains? What did they answer on the proxy-flow request for the Mercure and AI hosts (closed 18/11)?
- Dates: the memory notes say the DNS records were created on 05/11, but the DNS and load-balancer ticket was rewritten on 12/11 (name changed to the product domain) and closed on 13/11. Which date is right for each public name?

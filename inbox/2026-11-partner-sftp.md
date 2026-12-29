# Partner SFTP on SFTPGo, and the migration of legacy ProFTPD accounts without password resets
Period: 2026-11-05 → 2026-12-28
Domains: storage, security, containers, databases, documentation
Proposed role: led, implemented — work done within the manager's SFTPGo requirement (06/11, see Context); the user's host-name proposal accepted by the manager (06/11); the user set the isolation and layout rules (and reversed the layout once the data showed it was needed), ruled that partners must change nothing, forbade manual folder moves on production, ran the read-only inventories and the rehearsal on the server; conversion and compose changes written with an AI agent

## Context
Customers and partners exchange files with the application over SFTP (orders, exports, imports run by scheduled flows). The legacy servers run ProFTPD with accounts in a PostgreSQL table; the new Docker servers run SFTPGo, where the application creates accounts through the SFTPGo REST API. Production has 88 accounts; a cutover must not force partners to change passwords, keys or host-key trust.

Instruction from the manager (06/11): SFTPGo is needed for the new test environment, because there is no ProFTPD equivalent there [verified: Teams 06/11 with manager].

## Events
- 2026-11-05: the user asked for per-instance isolation — "just make it as the same archtecure one folder per instance"; "i need the subfolder to make sure that one client doesn't see other clients's file" [recalled: transcript 2026-11-05]
- 2026-11-06: the user proposed the host name of the recette SFTP service; the manager accepted and the user made the request [verified: Teams 06/11 with manager]
- 2026-11-06: the user found that two instances cannot share the same SFTP client login, and that the PHP 8 instance did not have the SFTPGo API enabled [verified: Teams 06/11 with manager] — an early sign of the later "unique SFTP logins per server" rule
- 2026-11-06: SFTPGo web admin without 2FA — user: "Don't need 2FA" [recalled: transcript 2026-11-06]
- 2026-11-09: accounts created by the application through the SFTPGo API, one FTP folder per instance; legacy code path `/storage/ftp` linked to the instance folder (files of the legacy batches were otherwise lost at each deployment) [verified: 29d8a92, 96e149d, PR #13]
- 2026-11-18/23: flows failed with "session not authenticated": the flow account did not exist in SFTPGo; created through the API, then its password aligned with the one the application stores (API update, no database write) [recalled: memory note sftp-flow-login]
- 2026-11-19: user: "For SFTP, let's make it stand by" [recalled: transcript 2026-11-19]
- 2026-11-24: nightly run: 10 SFTP logins OK; next blocker: the flows' working folders do not exist in the empty home. Application bugs found and reported to developers: password change from the app always fails (an empty JSON object re-sent as an array → HTTP 400); the SFTPGo branch drops the computed home folder; on the PHP 8 instance the flow command fails earlier on a date type conversion (application code) [recalled: memory note sftp-flow-login]
- 2026-11-24: layout reversed by the user: flat FTP folder like the legacy server, because legacy folders cannot be attributed to a platform reliably; isolation moves to unique SFTP logins per server [recalled: memory note ftp-flat-layout-decision]
- 2026-12-15: migration rehearsal planned on the PHP 8 test instance; read-only inventory: 40 accounts on the recette database, 88 on production with three password-hash formats (MD5-crypt, SHA-512-crypt, unsalted SHA-512 hex); proven on SFTPGo with a throwaway account: `{SHA512}`+lowercase hex logs in, base64 is refused → all production accounts can move without a password reset [recalled: memory note sftp-user-migration]
- 2026-12-17: user: "I'd like nothing change from the client side ... we copy the key, i think we can already do this for recette test" → old server's host keys presented by SFTPGo; production SFTP logs analysed (~173k sessions: host-key, KEX, cipher and client mix) to plan legacy algorithm support at cutover [recalled: transcript 2026-12-17, memory note sftp-user-migration]
- 2026-12-17: scope narrowed by the user to "the database user migration and copy one folder for test purpose"; port 21 and legacy SSH algorithms parked for the production cutover [recalled: memory note sftp-user-migration]
- 2026-12-21: rule from the user: "i can't do this for production because it's too delicate, so we prefer to avoid to move the folder manually, the pattern will be : the code won't change, the app reads always the same place, the disk place doesn't change, we need make a lien to connect the two" and keep recette and production consistent with the same skill [recalled: transcript 2026-12-21]
- 2026-12-21: merged: folders mounted at the legacy paths (mounts only, nothing moved), old host keys presented when present on the server, migration runbook and skill; rehearsal: 37 legacy accounts created in SFTPGo with passwords and homes unchanged, 2 left out (unproven format, recette only); hash fixtures: right password 200, wrong 401, RFC 4716 key login OK [verified: 53ef345, f6291ff, c1a13d5, 8abfcb8, PR #61, 2e1f14c, PR #63]
- 2026-12-17: test requested by the CTO passed on the PHP 8 test instance: the application's SFTPGo command (exists → create → exists → delete of a test account) works through the API; noted for developers: "exists" on a missing account logs an ERROR although it is the normal "no" answer [recalled: memory note sftp-user-migration]
- 2026-12-28: rehearsal goal reached: a real migrated account logged in with its original legacy password (API: right 200, wrong 401; SFTP login on the partner port OK); folder link proven: a file uploaded over SFTP landed in the migrated folder on disk, was read by the PHP 7 application at its legacy path, then deleted over SFTP; the old server's host key was not copied yet on recette [recalled: memory note sftp-user-migration]

## Diagnosis and root cause
- Flow login failures: account missing in SFTPGo, then folders missing in the home; plus two application bugs in the SFTPGo client code [recalled: memory note sftp-flow-login]
- Hash compatibility: the legacy unsalted SHA-512 hex values are accepted by SFTPGo only with the `{SHA512}` prefix and hex encoding [recalled: memory note sftp-user-migration]
- Per-instance subfolders impossible to fill by a disk copy, since legacy folders mix clients and platforms [recalled: memory note ftp-flat-layout-decision]

## What was done
- SFTPGo in the shared infra stack, web admin and API behind Traefik; accounts by API from the application
- Isolation by unique logins rather than folders (flat layout)
- Migration design: read-only inventory → one-off conversion (kept off the repository) → hash fixtures → rehearsal → cutover with account freeze; host keys copied; mounts at legacy paths
- Runbook folded into an AI skill; README context section

## Results and numbers
- 10 flow logins OK on 2026-11-24 [recalled: memory note sftp-flow-login]
- 37 accounts migrated in the rehearsal, 0 password resets; 88 production accounts eligible without reset [verified: PR #61, PR #63]
- End-to-end proof on 2026-12-28 with a real migrated account: login with its original password, upload visible to the application [recalled: memory note sftp-user-migration]
- ~173k production SFTP sessions analysed for algorithm use [recalled: memory note sftp-user-migration]

## Tools and technologies
SFTPGo (REST API, host keys, virtual folders), ProFTPD (mod_sql), PostgreSQL, password hash formats (md5crypt, sha512crypt, SHA-512), OpenSSH / RFC 4716 keys, Docker volumes and bind mounts, phpseclib3

## Decisions by the user
- 2026-11-05: one folder per instance (later reversed) — quotes above
- 2026-11-06: host name of the recette SFTP service (accepted by the manager) [verified: Teams 06/11 with manager]
- 2026-11-06: no 2FA on the test admin
- 2026-11-19: SFTP on standby
- 2026-11-24: flat layout like the legacy server [recalled: memory note ftp-flat-layout-decision]
- 2026-12-17: nothing may change on the client side; copy the host keys
- 2026-12-17: dump-access account still needed → dump folder mounted in SFTPGo only [recalled: memory note sftp-user-migration]
- 2026-12-21: never move folders by hand; mounts only; same layout and skill for recette and production

## What the user refused or ruled out
- Manual folder moves for the migration [recalled: transcript 2026-12-21]
- Side questions (port 21, legacy algorithms) during the recette rehearsal — stay on the goal [recalled: memory notes sftp-user-migration, stay-on-the-goal]
- Fixing leftovers created by automated tests (report, don't fix) [recalled: memory note sftp-user-migration]
- A password reset campaign for partners [recalled: memory note sftp-user-migration]

## Lessons / reusable patterns
- Prove hash compatibility with throwaway accounts before planning a reset
- Keep host keys to avoid "host key changed" on every partner client
- Move disks, not files: change mounts so code and data paths stay the same
- Count real protocol usage in logs before enabling legacy algorithms
- Change a design decision when the data contradicts it (subfolders → flat)

## Evidence (private)
Commits 29d8a92, 96e149d, 53ef345, f6291ff, c1a13d5, 8abfcb8, 2e1f14c; PR #13, #61, #63; Jira IDT-16842 (account limits in the code)

## Open questions for the user
- Did the developers fix the two SFTPGo client bugs?
- Login with a real MD5-crypt or SHA-512-crypt account (needs a password from the team) — done? (the SHA-512 hex case was proven on 2026-12-28)
- Production cutover date?

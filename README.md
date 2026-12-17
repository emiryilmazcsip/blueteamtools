# CTF Blue Team Toolkit

Portable, fast to deploy scripts for Windows, Windows Server, Linux, and Ubuntu defenders in authorized attack and defense events. The kit helps keep scored services online, capture evidence, rotate selected credentials, review persistence, and verify changes.

> **Status:** Starter kit. Test on event images before relying on it. Service names, ports, account rosters, and backup paths depend on your event.

## Contents

- [First 15 minutes](#first-15-minutes)
- [Safety and prerequisites](#safety-and-prerequisites)
- [Tool index](#tool-index)
- [Linux commands](#linux-commands)
- [Windows commands](#windows-commands)
- [Investigating findings](#investigating-findings)

## First 15 minutes

1. Record scored services, ports, service accounts, a working console path, and organizer required access.
2. Capture a baseline with `triage.sh` or `Triage.ps1` and move the report to restricted storage.
3. Test each service locally and from another host. A local TCP connection alone does not prove scoring succeeds.
4. Back up configurations and application data. Make an off host copy before changing anything.
5. Dry run password rotation for approved accounts. Apply in small batches; update dependent applications and check services again.
6. Inspect inbound firewall rules. Apply a reviewed allow list only after checking management and scoring traffic.
7. Investigate unfamiliar accounts, tasks, startup entries, services, and connections. Preserve evidence before removing confirmed persistence.

## Safety and prerequisites

- Run only on hosts you administer under event rules. Identify organizer and service identities before rotation.
- Windows scripts target Windows PowerShell 5.1 or later. Run change scripts elevated. Domain rotation requires the Active Directory module and suitable rights.
- Linux scripts use Bash and common system tools. Rotation needs `openssl`; firewall application needs `ufw`. Checks using `systemctl` apply to systemd hosts.
- Rotation creates a **plaintext credential CSV**. Use a restricted path, import it to an encrypted vault, and remove the host copy. Never commit credentials or triage reports.
- Firewall scripts change **inbound** policy only. Plan egress rules around real DNS, scoring, management, and application dependencies.
- Review findings before disabling accounts, stopping processes, deleting files, or restoring configuration. Review scripts make no such changes.

## Tool index

| ID | Tool | Platform | Purpose | Changes host? |
|---|---|---|---|---|
| L01 | `rotate-local.sh` | Linux | Rotate selected local passwords | Yes, with `--apply` |
| L02 | `accounts-audit.sh` | Linux | Review local and privileged accounts | No |
| L03 | `config-guard.sh` | Linux | Create or verify configuration hashes | Writes manifest for `snapshot` |
| L04 | `service-health.sh` | Linux | Check service state and local TCP ports | No |
| L05 | `process-review.sh` | Linux | Review processes, sockets, sessions | No |
| L06 | `firewall-view.sh` | Linux | Inspect available firewall backends | No |
| L07 | `persistence-audit.sh` | Linux | Review cron, systemd, SSH keys | No |
| L08 | `deep-diagnostics.sh` | Linux | Inspect network, services, logs | No |
| L09 | `triage.sh` | Linux | Save evidence snapshot | Writes report only |
| L10 | `backup.sh` | Linux | Archive selected paths | Writes backup only |
| L11 | `firewall-ufw.sh` | Linux | Set inbound TCP allow list | Yes, with `--apply` |
| W01 | `Rotate-DomainPasswords.ps1` | AD admin host | Rotate selected domain passwords | Yes, with `-Apply` |
| W02 | `Rotate-LocalPasswords.ps1` | Windows | Rotate selected local passwords | Yes, with `-Apply` |
| W03 | `Accounts-Audit.ps1` | Windows | Review local/admin accounts | No |
| W04 | `Config-Guard.ps1` | Windows | Create or verify configuration hashes | Writes manifest for `Snapshot` |
| W05 | `Service-Health.ps1` | Windows | Check service state and local TCP ports | No |
| W06 | `Process-Review.ps1` | Windows | Review processes, connections, sessions | No |
| W07 | `Firewall-View.ps1` | Windows | Inspect active firewall rules | No |
| W08 | `Persistence-Audit.ps1` | Windows | Review tasks, autoruns, services | No |
| W09 | `Deep-Diagnostics.ps1` | Windows | Inspect network, services, event errors | No |
| W10 | `Triage.ps1` | Windows | Save evidence snapshot | Writes report only |
| W11 | `Backup-Configs.ps1` | Windows | Archive selected paths | Writes backup only |
| W12 | `Firewall-Inbound.ps1` | Windows | Set inbound TCP allow list | Yes, with `-Apply` |

## Linux commands

Run from the repository root. Replace sample names, ports, and paths.

```bash
sudo bash linux/triage.sh ./baseline
sudo bash linux/accounts-audit.sh ./approved-users.txt
sudo bash linux/config-guard.sh snapshot ./configs.sha256 /etc/ssh /etc/nginx
sudo bash linux/config-guard.sh verify ./configs.sha256 /etc/ssh /etc/nginx
bash linux/service-health.sh ssh:22 nginx:80
sudo bash linux/process-review.sh
sudo bash linux/firewall-view.sh
sudo bash linux/persistence-audit.sh
sudo bash linux/deep-diagnostics.sh
sudo bash linux/backup.sh --dest /secure/backup --path /etc --path /var/www
sudo bash linux/rotate-local.sh --users alice,bob
sudo bash linux/rotate-local.sh --users alice,bob --apply --output /secure/rotated.csv
sudo bash linux/firewall-ufw.sh --allow-in 22,80,443
sudo bash linux/firewall-ufw.sh --allow-in 22,80,443 --apply
```

`approved-users.txt` has one username per line. Account differences require investigation. Store a trusted config manifest off host and inspect added files separately. `backup.sh` makes a tarball, not a consistent database dump; use your database's dump tool separately.

## Windows commands

Run from the repository root in Windows PowerShell. Use an elevated console for changes.

```powershell
.\windows\Triage.ps1 -OutputDirectory .\baseline
.\windows\Accounts-Audit.ps1 -ApprovedUsersFile .\approved-users.txt
.\windows\Config-Guard.ps1 -Mode Snapshot -Manifest .\configs.csv -Paths C:\inetpub\wwwroot,C:\Windows\System32\drivers\etc
.\windows\Config-Guard.ps1 -Mode Verify -Manifest .\configs.csv
.\windows\Service-Health.ps1 -Services W3SVC,WinRM -TcpPorts 80,5985
.\windows\Process-Review.ps1
.\windows\Firewall-View.ps1
.\windows\Persistence-Audit.ps1
.\windows\Deep-Diagnostics.ps1
.\windows\Backup-Configs.ps1 -Destination D:\BlueBackups -Paths C:\inetpub\wwwroot,C:\Windows\System32\drivers\etc
.\windows\Rotate-LocalPasswords.ps1 -Users alice,bob -OutputCsv D:\BlueBackups\local.csv
.\windows\Rotate-LocalPasswords.ps1 -Users alice,bob -Apply -OutputCsv D:\BlueBackups\local.csv
.\windows\Firewall-Inbound.ps1 -AllowTcpPorts 3389,80,443
.\windows\Firewall-Inbound.ps1 -AllowTcpPorts 3389,80,443 -Apply
```

For **approved AD accounts only**, from a host with the AD module:

```powershell
.\windows\Rotate-DomainPasswords.ps1 -Users alice,bob -OutputCsv D:\BlueBackups\domain.csv
.\windows\Rotate-DomainPasswords.ps1 -Users alice,bob -Apply -OutputCsv D:\BlueBackups\domain.csv
```

Do not use local rotation for domain accounts. The domain script refuses several common protected identities, but your event may have more service or organizer accounts. Review the roster first. `Verify` checks paths recorded in the manifest.

## Investigating findings

- **Unknown account:** Compare with the approved roster, recent logons, group membership, and service dependencies.
- **Suspicious connection:** Map its PID to an executable; review parent process, command line, destination, and logs.
- **Persistence:** Correlate a task, service, cron entry, or key with timestamps and authentication events. Save a copy before removal.
- **Service outage:** Check service state, local listener, firewall, application logs, and remote reachability. Restore only after identifying the failure.

Optional tools such as Sysinternals, YARA, `tcpdump`, Wireshark, or Zeek can deepen the investigation when event rules permit them. This kit does not bundle third party binaries.

## Reference

The README organization and tool index were inspired by [mamadub03/irsec_toolkit](https://github.com/mamadub03/irsec_toolkit). These scripts are original and are not copies of that repository's code.

## Extended tools: remote verification, recovery, credentials, and change control

These tools were added for problems that a local service check cannot catch. The `portable/` scripts run with Python 3.8 or newer on Windows, Linux, or a jump box. They use only the Python standard library. Run remote checks from a host with a path similar to the scoring system; testing from the service VM alone misses network and DNS failures. The example JSON files use documentation addresses and must be edited before use.

| Tool | Where | Purpose | Change or risk |
|---|---|---|---|
| `portable/remote-check.py` | Defender/jump box | Remote TCP and HTTP status/body checks | Sends brief connections/requests; no host changes |
| `portable/recovery-stage.py` | Defender/recovery box | Verify a trusted SHA-256 and extract ZIP/tar into a new staging directory | Writes staging files; never writes live paths |
| `portable/change-log.py` | Defender/jump box | Append an operator change entry | Writes a restricted JSONL log; avoid secrets in fields |
| `portable/allowlist-audit.py` | Windows/Linux VM | Compare local accounts and listening TCP ports to event roster | Read only; incomplete roster creates false alerts |
| `linux/credential-inventory.sh` | Linux VM | Account, session, SSH key file, service identity inventory | Read only; output is sensitive |
| `windows/Credential-Inventory.ps1` | Windows VM | Account, session, service/task identity, certificate inventory | Read only; output is sensitive |
| `linux/database-backup.sh` | Linux DB host | PostgreSQL or MySQL/MariaDB logical backup | Writes sensitive dump; can consume disk and load |
| `windows/Backup-SqlServer.ps1` | SQL Server host | SQL Server backup and `VERIFYONLY` | Writes sensitive backup; needs `sqlcmd` and DB rights |

### Remote service checks

Edit `portable/checks.example.json` and save it as `checks.json`. Each entry needs a unique `name` and either:

- `type: "tcp"`, `host`, and numeric `port`; or
- `type: "http"`, `url`, `expect_status`, and optionally `contains` for a short expected response string.

Run:

```bash
python3 portable/remote-check.py --config checks.json
```

```powershell
py -3 portable\remote-check.py --config checks.json
```

The script prints PASS/FAIL for each check and exits with code 1 if any fail. It reads at most 64 KiB of HTTP response and times out per entry. HTTP checks validate the server certificate by default. For authenticated services, use a test account and a service specific client or test script; do not put passwords in `checks.json`. A successful TCP handshake only proves that a port accepts connections. A successful HTTP response still may not prove an application transaction or scorer authentication. Do not point checks at hosts outside your event scope.

### Backup and recovery drill

For Linux file backups:

```bash
sudo bash linux/backup.sh --dest /mnt/offhost/blue --path /etc --path /var/www
sha256sum /mnt/offhost/blue/backup-HOST-TIMESTAMP.tar.gz
python3 portable/recovery-stage.py --archive /mnt/offhost/blue/backup-HOST-TIMESTAMP.tar.gz --sha256 TRUSTED_64_HEX_HASH --stage /mnt/recovery-drill
```

For Windows file backups:

```powershell
.\windows\Backup-Configs.ps1 -Destination D:\BlueBackups -Paths C:\inetpub\wwwroot,C:\Windows\System32\drivers\etc
Get-FileHash D:\BlueBackups\backup-HOST-TIMESTAMP.zip -Algorithm SHA256
py -3 portable\recovery-stage.py --archive D:\BlueBackups\backup-HOST-TIMESTAMP.zip --sha256 TRUSTED_64_HEX_HASH --stage D:\RecoveryDrill
```

Get the expected hash from a trusted, off host record. The stage directory must not exist yet. The tool rejects traversal paths and skips links and special entries. Inspect the staged files and permissions, then manually copy only the needed files into a stopped or safely quiesced service and restart it according to that service's procedure. **Do not restore over live paths without a rollback plan.** The staged extraction does not preserve original owners, ACLs, symbolic links, or service state. Test a real restore on a disposable VM before the event.

For PostgreSQL or MySQL/MariaDB, the backup helper uses the native dump client and existing local authentication; it does not accept a password argument:

```bash
sudo -u postgres bash linux/database-backup.sh --engine postgres --database appdb --dest /mnt/offhost/blue
bash linux/database-backup.sh --engine mysql --database appdb --dest /mnt/offhost/blue
```

PostgreSQL output is a custom format dump. `pg_restore --list file.pgdump` verifies it can be read, and an isolated test restore can use `createdb testrestore` followed by `pg_restore --dbname=testrestore file.pgdump`. MySQL output is SQL text; test it on an isolated instance using a disposable database or VM. Do not import an unreviewed dump into a scored database. Database backups can contain user data and secrets. Ensure space, transaction consistency, and database specific credentials before running. MySQL backup consistency depends on the storage engine and workload.

For SQL Server, `sqlcmd` and integrated authentication are required. The SQL Server service account must be able to write the destination:

```powershell
.\windows\Backup-SqlServer.ps1 -Database AppDB -Destination D:\BlueBackups -Server localhost
```

The script runs `BACKUP DATABASE` with checksum and `RESTORE VERIFYONLY`. `VERIFYONLY` is not a full test restore. Restore a copy on an isolated SQL Server instance and run an application smoke test before relying on it.

### Credential and session inventory

```bash
sudo bash linux/credential-inventory.sh > ./credentials-inventory.txt
```

```powershell
.\windows\Credential-Inventory.ps1 | Out-File .\credentials-inventory.txt
```

These scripts list account and service identities, active sessions, and credential store **locations or metadata**. They do not print password hashes, private keys, tokens, or secret values. Compare the output to the event roster. Review SSH `authorized_keys`, Windows certificates, database users, API tokens, and application secrets with the appropriate platform tools and owners. Changing a password does not revoke an SSH key, token, certificate, or existing session. Treat the inventory report as sensitive and keep it off public repositories.

### Event allow list

Copy `portable/allowlist.example.json` to `allowlist.json`. Populate **all expected local accounts**, including OS and service accounts, plus expected listening **TCP** ports for the specific VM. Optional `process_names` and `remote_addresses` lists compare process names and established TCP peers. Omit those keys until you have a reliable baseline; transient processes and peers make them noisy. Use a separate file for each role or host. The example is illustrative and will produce many false alerts if used as is.

```bash
python3 portable/allowlist-audit.py --config allowlist.json
```

```powershell
py -3 portable\allowlist-audit.py --config allowlist.json
```

The audit reports unlisted and missing accounts/ports, plus optional unexpected process names and established TCP peers. It exits 1 if anything unlisted appears. An unlisted item is an investigation lead, not proof of compromise. The tool does not see UDP listeners, remote domain accounts, containers with separate network namespaces, or application identities. It compares literal names and IP addresses, not IP ranges or DNS names. Include organizer and scoring IPs in `remote_addresses` if you enable that check, and investigate any other peer before blocking it. Update the roster after an approved change and keep it under team review. The separate account audit scripts can compare a simpler one-name-per-line roster.

### Change log and evidence

Record each meaningful action and its service check result. Keep the log on an isolated team share or regularly copy it off host. Use operator names or IDs, a concise action, a reason, and a ticket or report path for evidence. Do not paste credentials, tokens, full command lines with secrets, or sensitive log contents into the change log.

```bash
python3 portable/change-log.py --file ./changes.jsonl --host web01 --operator defender1 --action 'rotated alice password' --reason 'initial lockdown' --result 'HTTP check passed' --evidence 'triage-web01-001'
```

```powershell
py -3 portable\change-log.py --file .\changes.jsonl --host winweb01 --operator defender1 --action 'updated inbound allow list' --reason 'approved ports only' --result 'remote web check passed' --evidence 'ticket-12'
```

The file is append only by convention, not tamper proof. Back it up, restrict access, and use the event's official incident record if one is provided. Capture a before/after triage report and remote check output for changes that affect scoring.

## Recovery decision guide

1. **Service fails:** Run the remote check, then the local service health check. Save both results.
2. **Port closed locally:** Check service state, application logs, disk space, and configuration hashes. Restore a clean config only after reviewing the difference.
3. **Port open locally but remote check fails:** Check host firewall, upstream firewall, routes, DNS, and scoring source access. Do not broadly open the firewall without confirming event rules.
4. **Credentials fail:** Check whether a rotated password, service account, database user, key, or token is used by the application. Restore the application dependency with approved credentials.
5. **Box appears untrustworthy:** Preserve triage and logs, stage a trusted backup on an isolated host, rebuild or restore using the event's permitted procedure, and rerun remote checks.

## Known limitations

- The scripts cannot be truly identical on every machine: Windows editions, AD roles, Linux distributions, firewall managers, and scored applications vary.
- No automatic malware removal or process termination is included. Review evidence before containment.
- Password rotation is limited to explicitly named local or AD accounts. It does not rotate application secrets, database users, API keys, certificates, SSH keys, or tokens.
- File backups do not include a complete VM image. Database helpers cover PostgreSQL, MySQL/MariaDB, and SQL Server only. They require a tested isolated restore.
- Remote HTTP/TCP probes are basic availability checks. Add service specific authentication and transaction tests where scoring requires them.

## Core tool command and warning reference

| Tools | Typical use | Important warning |
|---|---|---|
| `triage.sh`, `Triage.ps1` | Save the initial state and repeat after a change | Reports can contain command lines, keys, network addresses, and personal data; restrict them. Linux privileged checks need `sudo`. |
| `accounts-audit.sh`, `Accounts-Audit.ps1` | Compare local users and administrators to a reviewed roster | Built in, organizer, and service accounts may look unfamiliar. Do not disable solely from a roster mismatch. |
| `config-guard.sh`, `Config-Guard.ps1` | Snapshot known good files, then verify later | Snapshot only after confirming files are clean. A hash mismatch identifies a change, not its cause; newly added files need a separate search. |
| `service-health.sh`, `Service-Health.ps1` | Check a daemon and local port after a change | Local availability is not remote scoring success. Choose real service names and ports. |
| `process-review.sh`, `Process-Review.ps1` | Investigate PIDs, command lines, sockets, sessions | A connection or odd parent process is a lead. Save evidence before terminating anything. |
| `firewall-view.sh`, `Firewall-View.ps1` | Review active firewall policy | Platform policy, upstream firewalls, and GPO may differ from the local view. |
| `persistence-audit.sh`, `Persistence-Audit.ps1` | Review cron/tasks, services, autoruns, and keys | Legitimate event agents often persist. Confirm ownership before removal. |
| `deep-diagnostics.sh`, `Deep-Diagnostics.ps1` | Examine network, failed services, and recent errors | Logs and routes can expose sensitive topology; store output securely. |
| `backup.sh`, `Backup-Configs.ps1` | Stage file backups | May read large directories and fill disk. Keep an off host copy. A ZIP/tar is not a database consistent backup. |
| `rotate-local.sh`, `Rotate-LocalPasswords.ps1` | Rotate explicitly named local users | Requires `--apply`/`-Apply`. Can break services and access. CSV contains plaintext passwords. |
| `Rotate-DomainPasswords.ps1` | Rotate approved AD users | Requires `-Apply`, AD module, and rights. Never bulk rotate service, organizer, `krbtgt`, or DSRM identities. Verify policy and dependencies first. |
| `firewall-ufw.sh`, `Firewall-Inbound.ps1` | Set an inbound TCP allow list | Requires `--apply`/`-Apply`. Can lock out management or scoring. Use console access and test every required service afterward. |

### Platform notes

Windows domain controllers need special care: local user management may not apply, and AD credentials can be shared by many services. Windows firewall policy can be changed by Group Policy. On Linux, `ufw` may coexist with `nftables`, `iptables`, `firewalld`, or container networking; inspect the effective policy before applying. Application restore procedures vary by service. The kit does not change outbound firewall rules, automatically revoke sessions, or delete persistence.

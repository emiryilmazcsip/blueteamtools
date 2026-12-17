#!/usr/bin/env bash
# Save a broad point-in-time host snapshot for comparison and evidence.
set -euo pipefail
# Reports can contain sensitive command lines and keys, so restrict permissions.
umask 077
out=${1:-"./triage-$(hostname)-$(date -u +%Y%m%dT%H%M%SZ)"}
mkdir -p "$out"
# A failing individual command is recorded without stopping the remaining triage.
capture() { local name=$1; shift; { "$@"; } >"$out/$name.txt" 2>&1 || true; }
capture identity id
capture users getent passwd
capture groups getent group
capture logins last -a
capture processes ps auxwwf
capture sockets ss -tulpn
capture connections ss -tunap
capture services systemctl list-units --type=service --all
capture timers systemctl list-timers --all
capture crontab crontab -l
capture root-crontab sudo crontab -l -u root
capture firewall sudo iptables-save
capture ufw sudo ufw status verbose
capture ssh-config sudo sshd -T
capture recent-files find /etc /var/www /tmp /var/tmp -xdev -type f -mtime -2 -printf '%TY-%Tm-%Td %TH:%TM:%TS %u %m %p\n'
capture auth-log sudo journalctl --since '2 hours ago' -u ssh -u sshd --no-pager
if [[ -d /home ]]; then
  capture authorized-keys find /home /root -name authorized_keys -type f -exec sh -c 'for f do echo "### $f"; cat "$f"; done' sh {} +
fi
printf 'Saved triage to %s\n' "$out"

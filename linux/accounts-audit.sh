#!/usr/bin/env bash
set -euo pipefail
approved=${1:-}
echo 'Local interactive accounts (review against your approved roster):'
getent passwd | awk -F: '($3 == 0 || ($3 >= 1000 && $3 < 65534)) {print $1 " uid=" $3 " shell=" $7}'
echo 'Privileged groups:'
getent group sudo wheel adm 2>/dev/null || true
echo 'Accounts with locked/unlocked password status (requires root):'
if ((EUID==0)); then while IFS=: read -r name _; do passwd -S "$name" 2>/dev/null || true; done < /etc/passwd; fi
if [[ -n $approved ]]; then
  [[ -f $approved ]] || { echo "Roster missing: $approved" >&2; exit 2; }
  echo 'Accounts absent from approved roster:'
  getent passwd | awk -F: '($3 == 0 || ($3 >= 1000 && $3 < 65534)) {print $1}' | while read -r name; do
    grep -Fxq -- "$name" "$approved" || printf '%s\n' "$name"
  done
fi

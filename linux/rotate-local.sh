#!/usr/bin/env bash
set -euo pipefail
umask 077
if [[ $# -lt 2 || ${1:-} != --users ]]; then
  echo 'Usage: sudo bash rotate-local.sh --users user1,user2 [--apply] [--output /secure/path.csv]' >&2; exit 2
fi
users=$2; shift 2
apply=0; output="./rotated-$(hostname)-$(date -u +%Y%m%dT%H%M%SZ).csv"
while (($#)); do
  case $1 in --apply) apply=1; shift;; --output) output=${2:?}; shift 2;; *) echo "Unknown option: $1" >&2; exit 2;; esac
done
IFS=, read -r -a names <<< "$users"
for name in "${names[@]}"; do
  [[ $name =~ ^[a-z_][a-z0-9_-]*[$]?$ ]] || { echo "Invalid user: $name" >&2; exit 2; }
  getent passwd "$name" >/dev/null || { echo "Missing user: $name" >&2; exit 2; }
done
if (( ! apply )); then printf 'Dry run: would rotate %s\n' "${names[*]}"; exit 0; fi
(( EUID == 0 )) || { echo 'Run as root' >&2; exit 1; }
[[ ! -e $output ]] || { echo "Refusing to overwrite: $output" >&2; exit 1; }
printf 'host,username,password\n' > "$output"
for name in "${names[@]}"; do
  password=$(openssl rand -base64 36 | tr -d '\n+/=' | cut -c1-32)
  printf '%s:%s\n' "$name" "$password" | chpasswd
  printf '"%s","%s","%s"\n' "$(hostname)" "$name" "$password" >> "$output"
done
chmod 600 "$output"
printf 'Rotated %s account(s). Store %s in an encrypted vault and delete the CSV.\n' "${#names[@]}" "$output"

#!/usr/bin/env bash
# Plan and optionally apply a UFW inbound TCP allow list.
set -euo pipefail
if [[ $# -lt 2 || $1 != --allow-in ]]; then echo 'Usage: sudo bash firewall-ufw.sh --allow-in 22,80,443 [--apply]' >&2; exit 2; fi
ports=$2; shift 2; apply=0
while (($#)); do case $1 in --apply) apply=1; shift;; *) echo "Unknown option: $1" >&2; exit 2;; esac; done
IFS=, read -r -a list <<< "$ports"
for port in "${list[@]}"; do [[ $port =~ ^[0-9]+$ ]] && ((port>=1 && port<=65535)) || { echo "Invalid port: $port" >&2; exit 2; }; done
# Print the proposed change first; no firewall settings change without --apply.
printf 'Plan: default deny incoming; allow TCP ports: %s\n' "$ports"
((apply)) || exit 0
((EUID==0)) || { echo 'Run as root' >&2; exit 1; }
command -v ufw >/dev/null || { echo 'ufw is required' >&2; exit 1; }
ufw status verbose
# Deny unsolicited inbound traffic only after management and scoring ports are known.
ufw default deny incoming
for port in "${list[@]}"; do ufw allow "$port/tcp"; done
ufw --force enable
ufw status numbered

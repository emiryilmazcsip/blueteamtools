#!/usr/bin/env bash
# Inspect the firewall backends installed on this host without changing rules.
set -u
# Different distributions use different backends, so query each available one.
for tool in ufw firewall-cmd nft iptables-save; do
  if command -v "$tool" >/dev/null 2>&1; then
    echo "### $tool"
    case $tool in ufw) ufw status verbose;; firewall-cmd) firewall-cmd --list-all;; nft) nft list ruleset;; iptables-save) iptables-save;; esac 2>&1 || true
  fi
done

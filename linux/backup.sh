#!/usr/bin/env bash
# Archive selected configuration paths and record a SHA-256 checksum.
set -euo pipefail
# Backups may contain secrets, so new files are owner readable only.
umask 077
if [[ $# -lt 2 || $1 != --dest ]]; then echo 'Usage: sudo bash backup.sh --dest /secure/path [--path /etc] [--path /var/www]' >&2; exit 2; fi
dest=$2; shift 2; paths=()
while (($#)); do case $1 in --path) paths+=("${2:?}"); shift 2;; *) echo "Unknown option: $1" >&2; exit 2;; esac; done
((${#paths[@]})) || paths=(/etc /var/www)
mkdir -p "$dest"
stamp=$(date -u +%Y%m%dT%H%M%SZ)
archive="$dest/backup-$(hostname)-$stamp.tar.gz"
# The archive is a file backup; databases need their own consistent dump.
tar -czf "$archive" -- "${paths[@]}"
sha256sum "$archive" > "$archive.sha256"
chmod 600 "$archive" "$archive.sha256"
printf 'Created %s\n' "$archive"

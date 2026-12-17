#!/usr/bin/env bash
# Make a PostgreSQL or MySQL logical dump using local client authentication.
set -euo pipefail
umask 077
if (($#!=6)) || [[ $1 != --engine || $3 != --database || $5 != --dest ]]; then
  echo 'Usage: bash database-backup.sh --engine postgres|mysql --database NAME --dest DIR' >&2; exit 2
fi
engine=$2; database=$4; dest=$6
[[ $database =~ ^[A-Za-z0-9_-]+$ ]] || { echo 'Invalid database name' >&2; exit 2; }
mkdir -p "$dest"
stamp=$(date -u +%Y%m%dT%H%M%SZ)
# Each engine needs its native dump tool; no password is passed on the command line.
case $engine in
  postgres)
    command -v pg_dump >/dev/null || { echo 'pg_dump is required' >&2; exit 1; }
    file="$dest/${database}-${stamp}.pgdump"
    pg_dump --format=custom --file="$file" -- "$database"
    pg_restore --list "$file" >/dev/null
    ;;
  mysql)
    command -v mysqldump >/dev/null || { echo 'mysqldump is required' >&2; exit 1; }
    file="$dest/${database}-${stamp}.sql"
    mysqldump --single-transaction --routines --triggers --events --databases "$database" > "$file"
    [[ -s $file ]] || { echo 'Dump is empty' >&2; exit 1; }
    ;;
  *) echo 'Engine must be postgres or mysql' >&2; exit 2;;
esac
chmod 600 "$file"
# The checksum helps detect transfer damage; still test a restore on an isolated database.
sha256sum "$file" > "$file.sha256"
chmod 600 "$file.sha256"
printf 'Created %s; copy off host and test restore on an isolated instance.\n' "$file"

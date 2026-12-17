#!/usr/bin/env bash
# Create a trusted file-hash baseline or check files against one.
set -euo pipefail
if (($#<3)); then echo 'Usage: bash config-guard.sh snapshot|verify MANIFEST path [path ...]' >&2; exit 2; fi
mode=$1; manifest=$2; shift 2
case $mode in
  # Snapshot only after confirming that the source files are clean.
  snapshot)
    umask 077
    [[ ! -e $manifest ]] || { echo "Refusing to overwrite $manifest" >&2; exit 1; }
    find "$@" -type f -print0 | sort -z | xargs -0 -r sha256sum > "$manifest"
    echo "Wrote $manifest; store a trusted copy off host."
    ;;
  # Verification checks saved paths and does not discover new files.
  verify)
    sha256sum -c -- "$manifest"
    ;;
  *) echo "Unknown mode: $mode" >&2; exit 2;;
esac

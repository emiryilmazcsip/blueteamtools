#!/usr/bin/env python3
# Verify a trusted archive hash and stage its regular files away from live services.
"""Verify an archive and extract regular files to a new staging directory."""
import argparse
import hashlib
import os
from pathlib import Path, PurePosixPath
import shutil
import sys
import tarfile
import zipfile

# Reject archive paths that could escape the new staging directory.
def safe_name(name):
    value = name.replace('\\', '/')
    path = PurePosixPath(value)
    if path.is_absolute() or not path.parts or any(part in ('..', '.') for part in path.parts) or ':' in path.parts[0]:
        raise ValueError(f'unsafe archive path: {name}')
    return path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--archive', required=True)
parser.add_argument('--sha256', required=True, help='trusted expected SHA-256 hash from off-host record')
parser.add_argument('--stage', required=True, help='new empty destination; never a live service path')
args = parser.parse_args()
archive = Path(args.archive)
stage = Path(args.stage)
if stage.exists():
    parser.error('staging directory already exists')
expected = args.sha256.lower()
if len(expected) != 64 or any(c not in '0123456789abcdef' for c in expected):
    parser.error('SHA-256 must be 64 hex characters')
h = hashlib.sha256()
with archive.open('rb') as stream:
    for block in iter(lambda: stream.read(1024 * 1024), b''):
        h.update(block)
# Do not unpack until the archive matches an independently trusted hash.
if h.hexdigest() != expected:
    parser.error('archive hash does not match trusted value')

# Skip links and special entries; operators must review staged files before restoring.
if zipfile.is_zipfile(archive):
    with zipfile.ZipFile(archive) as source:
        entries = source.infolist()
        skipped = 0
        for entry in entries:
            safe_name(entry.filename)
            if (entry.external_attr >> 16) & 0o170000 == 0o120000:
                skipped += 1
        stage.mkdir(parents=True)
        for entry in entries:
            if (entry.external_attr >> 16) & 0o170000 == 0o120000:
                continue
            target = stage.joinpath(*safe_name(entry.filename).parts)
            if entry.is_dir():
                target.mkdir(parents=True, exist_ok=True)
            else:
                target.parent.mkdir(parents=True, exist_ok=True)
                with source.open(entry) as inp, target.open('xb') as out:
                    shutil.copyfileobj(inp, out)
elif tarfile.is_tarfile(archive):
    with tarfile.open(archive, 'r:*') as source:
        entries = source.getmembers()
        skipped = 0
        for entry in entries:
            safe_name(entry.name)
            if not (entry.isfile() or entry.isdir()):
                skipped += 1
        stage.mkdir(parents=True)
        for entry in entries:
            if not (entry.isfile() or entry.isdir()):
                continue
            target = stage.joinpath(*safe_name(entry.name).parts)
            if entry.isdir():
                target.mkdir(parents=True, exist_ok=True)
            else:
                target.parent.mkdir(parents=True, exist_ok=True)
                with source.extractfile(entry) as inp, target.open('xb') as out:
                    shutil.copyfileobj(inp, out)
else:
    parser.error('expected ZIP or tar archive')
print(f'Hash verified. Staged {len(entries)-skipped} entries at {stage}; skipped {skipped} links/special entries. Review before copying to live paths.')

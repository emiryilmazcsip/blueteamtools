#!/usr/bin/env python3
"""Append a timestamped operator change record to a JSONL file (Python 3.8+)."""
import argparse
import datetime
import json
import os

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--file', required=True, help='restricted JSONL log path')
parser.add_argument('--host', required=True)
parser.add_argument('--operator', required=True)
parser.add_argument('--action', required=True)
parser.add_argument('--reason', required=True)
parser.add_argument('--result', required=True)
parser.add_argument('--evidence', default='', help='report path or ticket ID; no secrets')
args = parser.parse_args()
entry = {'utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
         'host': args.host, 'operator': args.operator, 'action': args.action,
         'reason': args.reason, 'result': args.result, 'evidence': args.evidence}
flags = os.O_WRONLY | os.O_APPEND | os.O_CREAT
fd = os.open(args.file, flags, 0o600)
try:
    with os.fdopen(fd, 'a', encoding='utf-8') as stream:
        stream.write(json.dumps(entry, ensure_ascii=False) + '\n')
finally:
    pass
print(f'Appended change record to {args.file}')

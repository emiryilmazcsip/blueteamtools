#!/usr/bin/env python3
# Probe TCP or HTTP services from a remote defender or jump box.
"""Run remote TCP/HTTP checks from a defender or jump box (Python 3.8+)."""
import argparse
import json
import socket
import sys
import urllib.error
import urllib.request

# Choose a short network timeout so failed services do not stall the whole run.
def check(item):
    kind = item['type']
    timeout = float(item.get('timeout', 3))
    if kind == 'tcp':
        with socket.create_connection((item['host'], int(item['port'])), timeout):
            return 'TCP connected'
    # HTTP checks can assert a status and expected response text, not just an open port.
    if kind == 'http':
        req = urllib.request.Request(item['url'], headers={'User-Agent': 'CTF-Blue-Health/1'})
        try:
            response = urllib.request.urlopen(req, timeout=timeout)
        except urllib.error.HTTPError as error:
            response = error
        with response:
            status = response.status
            body = response.read(65536).decode('utf-8', errors='replace')
        expected = int(item.get('expect_status', 200))
        if status != expected:
            raise ValueError(f'HTTP {status}, expected {expected}')
        needle = item.get('contains')
        if needle is not None and needle not in body:
            raise ValueError('expected body text missing')
        return f'HTTP {status}'
    raise ValueError(f'unknown check type: {kind}')

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config', required=True, help='JSON file with checks array')
    args = parser.parse_args()
    with open(args.config, encoding='utf-8') as stream:
        config = json.load(stream)
    failed = 0
    for item in config['checks']:
        name = item['name']
        try:
            detail = check(item)
            print(f'PASS {name}: {detail}')
        except (OSError, ValueError, KeyError, urllib.error.URLError) as error:
            failed += 1
            print(f'FAIL {name}: {error}')
    print(f'{len(config["checks"])-failed} passed, {failed} failed')
    return 1 if failed else 0

if __name__ == '__main__':
    sys.exit(main())

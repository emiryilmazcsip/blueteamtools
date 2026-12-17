#!/usr/bin/env python3
# Compare observed local identities and ports against a per-host event roster.
"""Compare host accounts, ports, and optional processes/peers to a roster."""
import argparse
import json
import platform
import re
import subprocess
import sys

# Collect local account names, TCP listeners, process names, and established peers.
def linux_inventory():
    import pwd
    accounts = {entry.pw_name for entry in pwd.getpwall()}
    result = subprocess.run(['ss', '-ltnH'], text=True, capture_output=True, check=True)
    ports = set()
    for line in result.stdout.splitlines():
        parts = line.split()
        if len(parts) >= 4:
            match = re.search(r':(\d+)$', parts[3])
            if match:
                ports.add(int(match.group(1)))
    processes = set(subprocess.run(['ps', '-eo', 'comm='], text=True, capture_output=True, check=True).stdout.splitlines())
    peers = set()
    result = subprocess.run(['ss', '-tnH', 'state', 'established'], text=True, capture_output=True, check=True)
    for line in result.stdout.splitlines():
        parts = line.split()
        if len(parts) >= 4:
            peer = parts[-1].rsplit(':', 1)[0].strip('[]')
            if peer:
                peers.add(peer)
    return accounts, ports, processes, peers

def windows_inventory():
    script = """$a=@(Get-LocalUser | Select-Object -ExpandProperty Name);
    $p=@(Get-NetTCPConnection -State Listen | Select-Object -ExpandProperty LocalPort -Unique);
    $n=@(Get-Process | Select-Object -ExpandProperty ProcessName -Unique);
    $r=@(Get-NetTCPConnection -State Established | Select-Object -ExpandProperty RemoteAddress -Unique);
    @{accounts=$a;ports=$p;processes=$n;peers=$r} | ConvertTo-Json -Compress"""
    result = subprocess.run(['powershell.exe', '-NoProfile', '-Command', script],
                            text=True, capture_output=True, check=True)
    data = json.loads(result.stdout)
    return set(data['accounts']), {int(p) for p in data['ports']}, set(data['processes']), set(data['peers'])

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--config', required=True)
args = parser.parse_args()
with open(args.config, encoding='utf-8') as stream:
    approved = json.load(stream)
try:
    actual_accounts, actual_ports, actual_processes, actual_peers = (windows_inventory() if platform.system() == 'Windows' else linux_inventory())
except (OSError, subprocess.CalledProcessError, ValueError) as error:
    parser.error(f'could not collect inventory: {error}')
allowed_accounts = set(approved['accounts'])
allowed_ports = {int(p) for p in approved['tcp_listen_ports']}
for name, values in [('unlisted accounts', actual_accounts - allowed_accounts),
                     ('missing accounts', allowed_accounts - actual_accounts),
                     ('unlisted TCP listeners', actual_ports - allowed_ports),
                     ('missing TCP listeners', allowed_ports - actual_ports)]:
    print(f'{name}: {", ".join(map(str, sorted(values))) or "none"}')
flagged = bool(actual_accounts - allowed_accounts or actual_ports - allowed_ports)
# Process and peer comparisons are optional because transient activity is noisy.
if 'process_names' in approved:
    unexpected = actual_processes - set(approved['process_names'])
    print(f'unlisted process names: {", ".join(sorted(unexpected)) or "none"}')
    flagged |= bool(unexpected)
if 'remote_addresses' in approved:
    unexpected = actual_peers - set(approved['remote_addresses'])
    print(f'unlisted established TCP peers: {", ".join(sorted(unexpected)) or "none"}')
    flagged |= bool(unexpected)
sys.exit(1 if flagged else 0)

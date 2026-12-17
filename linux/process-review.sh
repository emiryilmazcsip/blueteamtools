#!/usr/bin/env bash
# Correlate process trees, sockets, and interactive sessions during investigation.
set -u
echo '### processes'
# The process tree helps relate suspicious children to parent programs.
ps auxwwf
echo '### network sockets with owners'
# Socket owner information helps map a connection back to a PID.
ss -tunap 2>&1 || true
echo '### interactive sessions'
who -a 2>&1 || true
echo '### recent logins'
last -a -n 30 2>&1 || true

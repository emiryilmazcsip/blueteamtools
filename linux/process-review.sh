#!/usr/bin/env bash
set -u
echo '### processes'
ps auxwwf
echo '### network sockets with owners'
ss -tunap 2>&1 || true
echo '### interactive sessions'
who -a 2>&1 || true
echo '### recent logins'
last -a -n 30 2>&1 || true

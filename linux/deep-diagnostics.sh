#!/usr/bin/env bash
set -u
echo '### host and routes'
hostname -f 2>&1; ip -brief address 2>&1; ip route 2>&1
echo '### listeners'
ss -tulpn 2>&1
echo '### failed services'
systemctl --failed --no-pager 2>&1
echo '### recent high priority logs'
journalctl -p warning --since '1 hour ago' -n 100 --no-pager 2>&1
echo '### service configuration locations'
for path in /etc/ssh/sshd_config /etc/nginx/nginx.conf /etc/apache2/apache2.conf /etc/mysql/mariadb.conf.d /etc/docker/daemon.json; do
  [[ -e $path ]] && ls -ld -- "$path"
done

#!/usr/bin/env bash
# Review common Linux startup and persistence locations.
set -u
echo '### systemd enabled services and timers'
# Enabled units and timers can start code after a reboot.
systemctl list-unit-files --state=enabled --no-pager 2>&1 || true
systemctl list-timers --all --no-pager 2>&1 || true
echo '### cron entries and startup files'
# Show cron and SSH key file metadata for follow-up review.
find /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/systemd/system /etc/rc.local /home /root -maxdepth 3 \( -name 'authorized_keys' -o -name '*.service' -o -name '*.timer' -o -name 'crontab' -o -path '/etc/cron*' \) -type f -printf '%TY-%Tm-%Td %TH:%TM %u %m %p\n' 2>/dev/null || true
echo '### current user crontab'
crontab -l 2>&1 || true

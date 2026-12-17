#!/usr/bin/env bash
# Review credential-related identities and locations without printing secret values.
set -u
echo '### Accounts and password status (no hashes)'
getent passwd | awk -F: '{print $1 " uid=" $3 " shell=" $7}'
# Root can see account password status; this never prints password hashes.
if ((EUID==0)); then while IFS=: read -r name _; do passwd -S "$name" 2>/dev/null || true; done < /etc/passwd; fi
echo '### Active sessions'
who -a 2>&1 || true
loginctl list-sessions --no-legend 2>&1 || true
echo '### SSH authorized_keys files (metadata only)'
find /root /home -name authorized_keys -type f -printf '%u %m %p\n' 2>/dev/null || true
echo '### Service identities'
# Identify service users before rotating credentials that may be in use.
systemctl list-units --type=service --state=running --no-legend 2>/dev/null | awk '{print $1}' | while read -r unit; do
  user=$(systemctl show "$unit" -p User --value 2>/dev/null)
  [[ -n $user ]] && printf '%s runs as %s\n' "$unit" "$user"
done
echo '### Common credential store paths (names and permissions only)'
for path in /etc/ssh /etc/mysql /etc/postgresql /etc/nginx /etc/apache2 /etc/docker /root/.ssh; do
  [[ -e $path ]] && stat -c '%U %a %n' "$path"
done

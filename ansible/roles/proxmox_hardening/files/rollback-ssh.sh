#!/bin/sh
# Undoes the SSH change. Started by a timer unless the playbook disarms it.

for file in 00-nortia.conf 01-nortia-pve.conf; do
  if [ -e "/run/nortia-rollback/$file" ]; then
    cp "/run/nortia-rollback/$file" /etc/ssh/sshd_config.d/
  else
    rm -f "/etc/ssh/sshd_config.d/$file"
  fi
done

systemctl reload ssh
rm -r /run/nortia-rollback

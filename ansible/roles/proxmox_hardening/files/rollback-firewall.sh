#!/bin/sh
# Undoes the firewall change. Started by a timer unless the playbook disarms it.

# Removes all rules, and works even if this node has lost the cluster.
systemctl stop pve-firewall

# /etc/pve is read-only until the node has rejoined the cluster, so keep trying.
# The firewall stays off until both files are restored.
for path in /etc/pve/local/host.fw /etc/pve/firewall/cluster.fw; do
  backup="/run/nortia-rollback/${path##*/}"
  if [ -e "$backup" ]; then
    until cp "$backup" "$path"; do sleep 5; done
  else
    until rm -f "$path"; do sleep 5; done
  fi
done

systemctl start pve-firewall
rm -r /run/nortia-rollback

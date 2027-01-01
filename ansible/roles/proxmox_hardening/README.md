# proxmox_hardening

Hardens the Proxmox VE nodes in `pve_hosts`. Run it with [`proxmox-hardening.yml`](../../playbooks/proxmox-hardening.yml).

|Tag|Does|
| :--- | :--- |
|`sysctl`|Refuses ICMP redirects, doesn't send them, and hides kernel pointers|
|`rpcbind`|Stops and disables rpcbind, if nothing uses it|
|`ssh`|Installs [`00-nortia.conf`](../../../config/sshd/00-nortia.conf), plus an exception for root between cluster nodes|
|`firewall`|Enables the Proxmox firewall, one node at a time|

## Variables
Set these in `ansible/inventory/group_vars/pve_hosts.yml`, which is gitignored:

|Variable|Value|
| :--- | :--- |
|`proxmox_hardening_management_network`|VLAN 2 subnet, in CIDR notation|
|`proxmox_hardening_cluster_network`|VLAN 3 subnet, in CIDR notation|

The SSH exception uses each node's `ansible_host`, which must be its VLAN 2 address.

## Rollback
Before each SSH or firewall change, the node starts a 5 minute timer that restores the previous files. The playbook stops the timer only after a new SSH connection works, the cluster is quorate, and both Corosync links are connected. If it fails, wait for the rollback to finish before running it again.

To undo a change from the console without waiting, run `systemctl stop nortia-rollback.timer`, then `sh /run/nortia-rollback/rollback.sh`.

#!/bin/bash
## bootstrap a fresh debian host. safe to run again.
##
## usage: bootstrap.sh HOST
## HOST must log in as root, or as a user with passwordless sudo.
##
## to bootstrap something new, write a bootstrap_NAME function and call it in main.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"

ANSIBLE_KEY="$HOME/.ssh/ansible"

#share one connection, so a password or passphrase is only asked for once
SSH=(ssh -o ConnectTimeout=5 -o ControlMaster=auto -o ControlPersist=30 -o "ControlPath=$HOME/.ssh/bootstrap-%C")

#bail EX_CODE MSG
#
#print MSG and exit with status EX_CODE
bail(){
	if [ -z "${2:-}" ]; 
	 then
		EX_CODE=1
		MSG="$1"
	 else
		EX_CODE="$1"
		MSG="$2"
	fi
	printf '(%s)[%s] %b bailing!\n' "$0" "${FUNCNAME[1]}" "${MSG}"
	exit "${EX_CODE}"
}

#on_host FUNCTION [ARGS...]
#
#run a function from this script on HOST as root.
#only FUNCTION is sent, so it can't use other functions or variables from here
on_host(){
	"${SSH[@]}" -T "$HOST" 'if [ "$(id -u)" = 0 ]; then bash -s; else sudo -n bash -s; fi' <<- EOF
		set -euo pipefail
		$(declare -f "$1")
		$(printf '%q ' "$@")
	EOF
}

test_ssh(){
	echo "testing SSH connection to $HOST..."
	"${SSH[@]}" -n "$HOST" exit || bail "SSH connection to $HOST failed."
}

## ansible

bootstrap_ansible(){
	echo "bootstrapping ansible..."
	[ -f "$ANSIBLE_KEY" ] || ssh-keygen -t ed25519 -C ansible -f "$ANSIBLE_KEY"
	on_host setup_ansible "$(< "$ANSIBLE_KEY.pub")" || bail "ansible setup failed on $HOST."
	test_ansible
}

#setup_ansible PUBLIC_KEY
#
#runs on the host
setup_ansible(){
	local ssh_dir=/opt/ansible/.ssh

	dpkg -s sudo python3 >/dev/null 2>&1 || {
		apt-get update
		DEBIAN_FRONTEND=noninteractive apt-get install -y sudo python3
	}

	id ansible >/dev/null 2>&1 || useradd -rm -d /opt/ansible -s /bin/bash ansible

	install -d -o ansible -g ansible -m 700 "$ssh_dir"
	touch "$ssh_dir/authorized_keys"
	grep -qxF "$1" "$ssh_dir/authorized_keys" || echo "$1" >> "$ssh_dir/authorized_keys"
	chown ansible:ansible "$ssh_dir/authorized_keys"
	chmod 600 "$ssh_dir/authorized_keys"

	echo 'ansible ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/ansible
	chmod 440 /etc/sudoers.d/ansible
}

test_ansible(){
	ssh -n -o ConnectTimeout=5 -o PasswordAuthentication=no -o IdentitiesOnly=yes -i "$ANSIBLE_KEY" \
		"ansible@${HOST#*@}" sudo -n true || bail "ansible can't log in or use sudo on $HOST."
}

main(){
	(($# == 1)) || bail "usage: $0 HOST"
	HOST="$1"
	test_ssh
	bootstrap_ansible
	echo "$HOST is ready."
}; main "$@"

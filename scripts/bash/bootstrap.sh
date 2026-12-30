#!/bin/bash
## bootstrap fresh debian, fedora, rhel or arch hosts. safe to run again.
##
## usage: bootstrap.sh [-f KEY_DIR] HOST
##        bootstrap.sh [-f KEY_DIR] {HOST1,HOST2,...}
## keys are saved as KEY_DIR/HOST-ansible. KEY_DIR defaults to ~/.ssh
## HOST must log in as root, or as a user with passwordless sudo.
##
## to bootstrap something new, write a bootstrap_NAME function and call it in main.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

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
	LOG_CALLER="${FUNCNAME[1]}" log error "$MSG bailing!"
	exit "${EX_CODE}"
}

#on_host FUNCTION [ARGS...]
#
#run a function from this script on HOST as root.
#only FUNCTION is sent, so it can't use other functions or variables from here
on_host(){
	#single quotes are intentional: $(id -u) has to expand on the host
	# shellcheck disable=SC2016
	"${SSH[@]}" -T "$HOST" 'if [ "$(id -u)" = 0 ]; then bash -s; else sudo -n bash -s; fi' <<- EOF
		set -euo pipefail
		$(declare -f "$1")
		$(printf '%q ' "$@")
	EOF
}

test_ssh(){
	log info "testing SSH connection to $HOST..."
	"${SSH[@]}" -n "$HOST" exit || bail "SSH connection to $HOST failed."
}

#install_packages NAME...
#
#runs on the host. does nothing if every package is already installed
install_packages(){
	if command -v apt-get >/dev/null; then
		dpkg -s "$@" >/dev/null 2>&1 && return
		apt-get update
		DEBIAN_FRONTEND=noninteractive apt-get install -y "$@"
	elif command -v dnf >/dev/null; then
		rpm -q --whatprovides "$@" >/dev/null 2>&1 && return
		dnf install -y "$@"
	elif command -v pacman >/dev/null; then
		pacman -T "$@" >/dev/null && return
		#arch doesn't support partial upgrades, so this upgrades everything
		pacman -Syu --needed --noconfirm "$@"
	else
		echo "no supported package manager (apt-get, dnf, pacman)" >&2
		return 1
	fi
}

## ansible

bootstrap_ansible(){
	log info "bootstrapping ansible..."
	[ -f "$ANSIBLE_KEY" ] || ssh-keygen -t ed25519 -C ansible -f "$ANSIBLE_KEY" -N ""
	on_host install_packages sudo python3 || bail "package install failed on $HOST."
	on_host setup_ansible "$(< "$ANSIBLE_KEY.pub")" || bail "ansible setup failed on $HOST."
	test_ansible
}

#setup_ansible PUBLIC_KEY
#
#runs on the host
setup_ansible(){
	local ssh_dir=/opt/ansible/.ssh

	id ansible >/dev/null 2>&1 || useradd -rm -d /opt/ansible -s /bin/bash ansible

	install -d -o ansible -g ansible -m 700 "$ssh_dir"
	touch "$ssh_dir/authorized_keys"
	grep -qxF "$1" "$ssh_dir/authorized_keys" || echo "$1" >> "$ssh_dir/authorized_keys"
	chown ansible:ansible "$ssh_dir/authorized_keys"
	chmod 600 "$ssh_dir/authorized_keys"

	#selinux (fedora, rhel) doesn't treat /opt/ansible as a home directory
	if command -v selinuxenabled >/dev/null && selinuxenabled; then
		chcon -R -t ssh_home_t "$ssh_dir"
	fi

	echo 'ansible ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/ansible
	chmod 440 /etc/sudoers.d/ansible
}

test_ansible(){
	ssh -n -o ConnectTimeout=5 -o PasswordAuthentication=no -o IdentitiesOnly=yes -i "$ANSIBLE_KEY" \
		"ansible@${HOST#*@}" sudo -n true || bail "ansible can't log in or use sudo on $HOST."
}

main(){
	local opt key_dir="$HOME/.ssh" usage="usage: $0 [-f KEY_DIR] HOST | {HOST1,HOST2,...}"
	while getopts f: opt; do
		case "$opt" in
			f) key_dir="$OPTARG" ;;
			*) bail "$usage" ;;
		esac
	done
	shift $((OPTIND - 1))

	(($# > 0)) || bail "$usage"
	[ -d "$key_dir" ] || bail "$key_dir is not a directory."

	#the shell expands {foo,bar} into separate arguments
	local rc passed=() failed=()
	for HOST in "$@"; do
		ANSIBLE_KEY="${key_dir%/}/${HOST#*@}-ansible"
		#subshell, so a failed host doesn't stop the rest.
		#not "if (...)" or "(...) ||", which would turn off set -e inside it
		set +e
		(set -e; test_ssh; bootstrap_ansible)
		rc=$?
		set -e
		if ((rc == 0)); then
			passed+=("$HOST")
			log ok "$HOST is ready."
		else
			failed+=("$HOST")
			log error "$HOST failed (exit $rc)."
		fi
	done

	printf '\nSummary:\nPASS: %i %s\nFAIL: %i %s\n' \
		"${#passed[@]}" "${passed[*]}" "${#failed[@]}" "${failed[*]}"
	((${#failed[@]} == 0))
}; main "$@"

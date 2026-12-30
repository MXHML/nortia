#!/bin/bash
# shellcheck disable=SC2160

# common aliases
alias rsync-to-remote="rsync -avzP"
##

#pve-leave-cluster: leave a Proxmox VE cluster and clean corosync
#
#THIS FUNCTION IS DESTRUCTIVE! USE WITH CAUTION!
#
#EXIT CODES
# 0		OK
#	1		general error
#	2		user declined to proceed
pve-leave-cluster(){
	local yn
	read -rp "This script is destructive! Proceed? (y/N)" yn
	case ${yn} in
		y|Y) ;;
		n|N) return 2 ;;
		*) return 1 ;;
	esac

	#stop at the first failure, since we're messing with important PVE daemons and files.
	#explicit returns, because set -e is ignored if the caller tests our exit status
	systemctl stop pve-cluster || return 1
	systemctl stop corosync || return 1
	pmxcfs -l || return 1
	rm -f /etc/pve/corosync.conf || return 1
	rm -rf /etc/corosync/* || return 1
	killall pmxcfs || return 1
	systemctl start pve-cluster || return 1
	rm -f /var/lib/corosync/* || return 1

	echo "done. it's probably a good idea to reboot now, but it is not required."
	echo "then, on a remaining cluster node, run: pvecm delnode ${HOSTNAME%%.*}"
}
##

# test function
hello-world(){
	echo "hello, world!"
	return 0
}
##

# log LEVEL MESSAGE...
#
# print "TIMESTAMP LEVEL (SCRIPT)[CALLER] MESSAGE" to stderr.
# LEVEL is info, ok, warn or error.
# colored only on a terminal; set NO_COLOR to turn colors off.
# set LOG_CALLER to report a different caller (for wrappers like bail).
log(){
	local level="$1" color reset=""
	shift
	case "$level" in
		info)	color=34 ;;	# blue
		ok)		color=32 ;;	# green
		warn)	color=33 ;;	# yellow
		error)	color=31 ;;	# red
		*)		color=0 ;;
	esac
	if [[ -t 2 && -z "${NO_COLOR:-}" ]]; then
		color=$'\e['"${color}m"
		reset=$'\e[0m'
	else
		color=""
	fi
	printf '%s %s%-5s%s (%s)[%s] %s\n' "$EPOCHSECONDS" "$color" "${level^^}" "$reset" \
		"$0" "${LOG_CALLER:-${FUNCNAME[1]:-main}}" "$*" >&2
}
##

# lsfuncs [FUNCTION...]
#
# return a list of functions defined in this script as separate arguments
#
# if FUNCTION is passed, check if it is a valid function.
# 	if FUNCTION is valid, EXIT 0
# 	if FUNCTION is NOT valid, EXIT 1
lsfuncs() {
	local fn rc=0
	(( $# )) && rc=1	# searching: assume not found until matched

	shopt -s extdebug
	# Loop over every function name currently in the shell
	while read -r _ _ fn; do
		# Skip functions whose source file isn't this script
		[[ "$(declare -F "$fn")" == *" ${BASH_SOURCE[0]}" ]] || continue
		[[ "$fn" == "lsfuncs" || "$fn" == "log" ]] && continue

		if (( $# == 0 )); then
			echo "$fn"
		elif [[ "$1" == "$fn" ]]; then
			rc=0
			break
		fi
	done < <(declare -F)
	shopt -u extdebug
	return "$rc"
}

# stop here when sourced, so only the functions are loaded
[[ "${BASH_SOURCE[0]}" == "$0" ]] || return 0

if (($# == 0));
 then
	echo "expected SUBCOMMAND, but got nothing. bailing!"
	printf 'available subcommands:\n%s\n' "$(lsfuncs)"

else
	#check every name before running any, so a typo can't leave things half done
	for cmd in "$@"; do
		if ! lsfuncs "$cmd"; then
			echo "$cmd is INVALID!"
			exit 1
		fi
	done

	for cmd in "$@"; do
		"$cmd" || exit
	done
fi

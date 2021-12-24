#!/usr/bin/env bash

set -Eeuo pipefail
trap cleanup SIGINT SIGTERM ERR EXIT

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" &>/dev/null && pwd -P)

# Just a stupid banner and title change
change_title_print_banner() {
    echo "|-----------------------------------------------------|"
    echo "|                                                     |"
    echo "|          :: dns tls relay assistant ::              |"
    echo "|                                  by zach            |"
    echo "|                                                     |"
    echo "|-----------------------------------------------------|"
    echo ""
    printf '\033]2;dns tls relay assistant\a'
}

# Get/Set the directory for the dns over tls relay
change_directory() {
    echo "Please specify the directory of dns-tls-relay-master (downloaded from https://www.github.com/DOWRIGHTTV/dns-tls-relay) here : "
    read -r dot_relay_dir
    cd "$dot_relay_dir" || exit
}

# Gets the interface IP that will be used as the DNS server
get_interface_ip() {
    msg "${RED}!! ATTENTION !!${NOFORMAT} : This IP goes into your preferred DNS server on your HOST OS"
    msg "Enter interface IP here (ex. 127.0.0.1): "
    read -r interface_ip
}

# User provides the DoT supported DNS server (Cloudflare, Quad9, etc) as long as it supports DoT
set_dot_server() {
    msg "Enter your preferred primary DNS provider here (ex. 9.9.9.9):"
    read -r primary_dns

    msg "Enter your preferred secondary DNS provider here (ex. 149.112.112.112):"
    read -r secondary_dns

    primary="$primary_dns"
    secondary="$secondary_dns"
}

set_keep_alive() {
    msg "Enter your preferred keep alive here (4, 6, 8):"
    read -r keep_alive
}

# running the python script with the requested arguments
run_with_arguments() {
    printf '\033]2;DNS TLS Relay\a' # literally just changes the title of terminal
    msg "${RED}!! ATTENTION !! ${NOFORMAT}: If you use Linux with NetworkManager, Run 'sudo systemctl restart NetworkManager.service' to ensure everything works (you should see connections being made)"
    python3 ./run_relay.py -l"$interface_ip" -r "$primary" "$secondary" -k"$keep_alive" -c
}

usage() {
  cat <<EOF
Usage: $(basename "${BASH_SOURCE[0]}") [-h] [-v] [-f] -p param_value arg1 [arg2...]

User friendly way of running DOWRIGHT's dns tls relay (privacy proxy).

Available options:

-h, --help      Print this help and exit
-v, --verbose   Print script debug info
EOF
  exit
}

cleanup() {
  trap - SIGINT SIGTERM ERR EXIT
  # script cleanup here
}

setup_colors() {
  if [[ -t 2 ]] && [[ -z "${NO_COLOR-}" ]] && [[ "${TERM-}" != "dumb" ]]; then
    NOFORMAT='\033[0m' RED='\033[0;31m' GREEN='\033[0;32m' ORANGE='\033[0;33m' BLUE='\033[0;34m' PURPLE='\033[0;35m' CYAN='\033[0;36m' YELLOW='\033[1;33m'
  else
    NOFORMAT='' RED='' GREEN='' ORANGE='' BLUE='' PURPLE='' CYAN='' YELLOW=''
  fi
}

msg() {
  echo >&2 -e "${1-}"
}

die() {
  local msg=$1
  local code=${2-1} # default exit status 1
  msg "$msg"
  exit "$code"
}

parse_params() {
  # default values of variables set from params
  flag=0
  param=''

  while :; do
    case "${1-}" in
    -h | --help) usage ;;
    -v | --verbose) set -x ;;
    --no-color) NO_COLOR=1 ;;

# NOT NEEDED
#    -f | --flag) flag=1 ;; # example flag
#    -p | --param) # example named parameter
#      param="${2-}"
#      shift
#      ;;
    -?*) die "${RED}Unknown option: $1 ${NOFORMAT}" ;;
    *) break ;;
    esac
    shift
  done

  args=("$@")

# NOT NEEDED
# check required params and arguments
#  [[ -z "${param-}" ]] && die "Missing required parameter: param"
#  [[ ${#args[@]} -eq 0 ]] && die "Missing script arguments"

  return 0
}

# check if script ran as sudo
if [ "$UID" -gt 0 ]; then
     msg "Sorry, this script must be run as ROOT!"
     exit 1
fi

parse_params "$@"
setup_colors

# script logic here
clear
change_title_print_banner
change_directory
get_interface_ip
set_dot_server
set_keep_alive
msg "${GREEN}... dns-tls-assistant complete ...${NOFORMAT}"
run_with_arguments


# NOT NEEDED
# msg "${RED}Read parameters:${NOFORMAT}"
# msg "- flag: ${flag}"
# msg "- param: ${param}"
# msg "- arguments: ${args[*]-}"
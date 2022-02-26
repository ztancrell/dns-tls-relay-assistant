#!/usr/bin/env bash

# Just a stupid banner and title change
function change_title_print_banner() {
    printf '\033]2;dns tls relay assistant\a'
    echo "|-----------------------------------------------------|"
    echo "|                                                     |"
    echo "|          :: dns tls relay assistant ::              |"
    echo "|                                  by zach            |"
    echo "|                                                     |"
    echo "|-----------------------------------------------------|"
    echo ""
}

# Get/Set the directory for the dns over tls relay
function change_directory() {
    echo "Please specify the directory of dns-tls-relay-master (downloaded from https://www.github.com/DOWRIGHTTV/dns-tls-relay) here : "
    read -r dot_relay_dir
    cd "$dot_relay_dir" || die "$1"
}

# Gets the interface IP that will be used as the DNS server
function get_interface_ip() {
    msg "!! ATTENTION !! : This IP goes into your preferred DNS server on your HOST OS"
    msg "Enter interface IP here (ex. 127.0.0.1): "
    read -r interface_ip
}

# User provides the DoT supported DNS server (Cloudflare, Quad9, etc) as long as it supports DoT
function set_dot_server() {
    msg "Enter your preferred primary DNS provider here (ex. 9.9.9.9):"
    read -r primary_dns

    msg "Enter your preferred secondary DNS provider here (ex. 149.112.112.112):"
    read -r secondary_dns

    primary="$primary_dns"
    secondary="$secondary_dns"
}

function set_keep_alive() {
    msg "Enter your preferred keep alive here (4, 6, 8):"
    read -r keep_alive
}

# running the python script with the requested arguments
function run_with_arguments() {
    printf '\033]2;DNS TLS Relay\a' # literally just changes the title of terminal
    msg "!! ATTENTION !! : If you use Linux with NetworkManager, Run 'sudo systemctl restart NetworkManager.service' to ensure everything works (you should see connections being made)"
    python3 ./run_relay.py -l"$interface_ip" -r "$primary" "$secondary" -k"$keep_alive" -c -v
}

function msg() {
  echo >&2 -e "${1-}"
}

function die() {
  local msg=$1
  local code=${2-1} # default exit status 1
  msg "$msg"
  exit "$code"
}

function main() {
  clear
  change_title_print_banner
  change_directory
  get_interface_ip
  set_dot_server
  set_keep_alive
  msg "... dns-tls-assistant complete ..."
  run_with_arguments
}

# check if script ran as sudo
if [ "$UID" -gt 0 ]; then
  msg "Sorry, this script must be run as ROOT!"
  die "$1"
else
  main # run the code when ran as sudo
fi
#!/usr/bin/env bash

# Get/Set the directory for the dns over tls relay
change_directory() {
  printf "Please specify the DNS TLS RELAY directory : "
  printf '\n'
  read -r dot_relay_dir
  cd "$dot_relay_dir" || exit
}

# Gets the interface IP that will be used as the DNS server
get_interface_ip() {
  printf "!! ATTENTION !! : This IP goes into your preferred DNS server on your HOST OS"
  printf '\n'
  printf "Enter interface IP here (ex. 127.0.0.1): "
  printf '\n'
  read -r interface_ip
}

# User provides the DoT supported DNS server (Cloudflare, Quad9, etc) as long as it supports DoT
set_dot_server() {
  printf "Enter your preferred primary DNS provider here (ex. 9.9.9.9):"
  printf '\n'
  read -r primary_dns

  printf "Enter your preferred secondary DNS provider here (ex. 149.112.112.112):"
  printf '\n'
  read -r secondary_dns

  primary="$primary_dns"
  secondary="$secondary_dns"
}

set_keep_alive() {
  printf "Enter your preferred keep alive here (4, 6, 8):"
  printf '\n'  
  read -r keep_alive
}

# running the python script with the requested arguments
run_with_arguments() {
  printf '\033]2;DNS TLS Relay\a' # literally just changes the title of terminal
  printf "!! ATTENTION !! : If you use Linux with NetworkManager, Run 'sudo systemctl restart NetworkManager.service' to ensure everything works (you should see connections being made)"
  printf '\n'
  python3 ./run_relay.py -l"$interface_ip" -r "$primary" "$secondary" -k"$keep_alive" -c -v
}

die() {
  local msg=$1
  local code=${2-1} # default exit status 1
  printf '%s' "$msg"
  exit "$code"
}

main() {
  # check if script ran as sudo
  if [ "$UID" -gt 0 ]; then
    printf "Sorry, this script must be run as ROOT!"
    printf '\n'
    die "1"
  fi
    clear
    
    printf '\033]2;dns tls relay assistant\a'
    printf '\n'
    printf "
    |-----------------------------------------------------|
    |                                                     |
    |          :: dns tls relay assistant ::              |
    |                                  by zach            |
    |                                                     |
    |-----------------------------------------------------|
    "

    change_directory
    get_interface_ip
    set_dot_server
    set_keep_alive
    printf '\n'
    printf "... dns-tls-assistant complete ..."
    printf '\n'  
    run_with_arguments
}

main
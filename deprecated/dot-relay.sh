#!/usr/bin/env bash

# Get/Set the directory for the dns over tls relay
change_directory() {
    echo "|-----------------------------------------------------|"
    echo "|                                                     |"
    echo "|          :: dns tls relay assistant ::              |"
    echo "|                                  by zach            |"
    echo "|                                                     |"
    echo "|-----------------------------------------------------|"
    echo ""
    printf '\033]2;dns tls relay assistant\a'
    echo "Please specify the directory of dns-tls-relay-master (downloaded from https://www.github.com/DOWRIGHTTV/dns-tls-relay) here : "
    read -r dot_relay_dir
    cd "$dot_relay_dir" || exit
}

# Gets the interface IP that will be used as the DNS server
get_interface_ip() {
    echo ""
    echo "!! ATTENTION : This IP goes into your preferred DNS server on your HOST OS !!"
    echo ""
    echo "Enter interface IP here (ex. 127.0.0.1): "
    read -r interface_ip
}

# User provides the DoT supported DNS server (Cloudflare, Quad9, etc) as long as it supports DoT
set_dot_server() {
    echo ""
    echo "Enter your preferred primary DNS provider here (ex. 9.9.9.9):"
    read -r primary_dns

    echo "Enter your preferred secondary DNS provider here (ex. 149.112.112.112):"
    read -r secondary_dns

    primary="$primary_dns"
    secondary="$secondary_dns"
}

set_keep_alive() {
    echo ""
    echo "Enter your preferred keep alive here (4, 6, 8):"
    read -r keep_alive
}

# running the python script with the requested arguments
run_with_arguments() {
    printf '\033]2;DNS TLS Relay\a' # literally just changes the title of terminal
    echo ""
    echo "!! ATTENTION : If you use Linux with NetworkManager, Run 'sudo systemctl restart NetworkManager.service' to ensure everything works (you should see connections being made) !!"
    echo ""
    python3 run_relay.py -l"$interface_ip" -r "$primary" "$secondary" -k"$keep_alive" -c
}

# MAIN CODE

# check if script ran as sudo
if [ "$UID" -gt 0 ]; then
     echo "Sorry, this script must be run as ROOT!"
     exit 1
fi

clear
change_directory
get_interface_ip
set_dot_server
set_keep_alive
echo "... dns-tls-assistant complete ..."
echo
run_with_arguments
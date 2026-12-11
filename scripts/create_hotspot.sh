#!/usr/bin/env bash
# Create (first run only) and start a Wi-Fi hotspot with NetworkManager.
#
#   scripts/create_hotspot.sh [ssid] [wifi-interface]
#
# ssid defaults to HotspotXXX; the interface defaults to the first Wi-Fi device.
# The password is asked for (or read from $HOTSPOT_PASSWORD) and is stored by
# NetworkManager, never in this repo.
set -euo pipefail

SSID=${1:-HotspotXXX}
IFACE=${2:-$(nmcli -t -f DEVICE,TYPE device | awk -F: '$2 == "wifi" { print $1; exit }')}

if [[ -z $IFACE ]]; then
    echo "No Wi-Fi interface found (pass one as the second argument)." >&2
    exit 1
fi

if ! nmcli -t -f NAME connection show | grep -qxF "$SSID"; then
    password=${HOTSPOT_PASSWORD:-}
    if [[ -z $password ]]; then
        read -rsp "Password for $SSID (at least 8 characters): " password
        echo
    fi
    nmcli connection add type wifi ifname "$IFACE" con-name "$SSID" autoconnect no ssid "$SSID"
    nmcli connection modify "$SSID" 802-11-wireless.mode ap 802-11-wireless.band bg ipv4.method shared
    nmcli connection modify "$SSID" wifi-sec.key-mgmt wpa-psk wifi-sec.psk "$password"
    # If a device cannot connect, try WPA2-only:
    # nmcli connection modify "$SSID" wifi-sec.proto rsn wifi-sec.pairwise ccmp wifi-sec.group ccmp
fi

nmcli connection up "$SSID"

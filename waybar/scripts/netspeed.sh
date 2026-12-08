#!/bin/bash
# ~/.config/waybar/scripts/netspeed.sh
# Shows real-time download / upload speed next to the wifi module.
# Returns empty string when collapsed so waybar hides the module.

STATE_FILE="/tmp/waybar-stats-expanded"

if [ ! -f "$STATE_FILE" ]; then
    echo '{"text": "", "tooltip": ""}'
    exit 0
fi

# Auto-detect the default network interface
iface=$(ip route get 1.1.1.1 2>/dev/null | awk '/dev/ { for(i=1;i<=NF;i++) if($i=="dev") print $(i+1) }' | head -1)

if [ -z "$iface" ]; then
    echo '{"text": "󰤭 no iface", "tooltip": "No active network interface"}'
    exit 0
fi

rx_path="/sys/class/net/${iface}/statistics/rx_bytes"
tx_path="/sys/class/net/${iface}/statistics/tx_bytes"

rx1=$(cat "$rx_path" 2>/dev/null || echo 0)
tx1=$(cat "$tx_path" 2>/dev/null || echo 0)
sleep 1
rx2=$(cat "$rx_path" 2>/dev/null || echo 0)
tx2=$(cat "$tx_path" 2>/dev/null || echo 0)

rx_bps=$(( rx2 - rx1 ))
tx_bps=$(( tx2 - tx1 ))

format_speed() {
    local bps=$1
    if   (( bps >= 1073741824 )); then printf "%.1f GB/s" "$(echo "scale=1; $bps/1073741824" | bc)"
    elif (( bps >= 1048576    )); then printf "%.1f MB/s" "$(echo "scale=1; $bps/1048576"    | bc)"
    elif (( bps >= 1024       )); then printf "%.0f KB/s" "$(echo "scale=0; $bps/1024"       | bc)"
    else printf "%d B/s" "$bps"
    fi
}

rx_fmt=$(format_speed "$rx_bps")
tx_fmt=$(format_speed "$tx_bps")

text="󰇚 ${rx_fmt}  󰕒 ${tx_fmt}"
tooltip="Interface: ${iface}\nDown: ${rx_fmt}\nUp:   ${tx_fmt}"

printf '{"text": "%s", "tooltip": "%s"}\n' "$text" "$tooltip"

#!/bin/bash
# ~/.config/waybar/scripts/toggle-stats.sh
# Toggles a state file and sends SIGRTMIN+9 to waybar to refresh
# signal 9 = SIGRTMIN+9, matches "signal": 9 in the config

STATE_FILE="/tmp/waybar-stats-expanded"

if [ -f "$STATE_FILE" ]; then
    rm "$STATE_FILE"
else
    touch "$STATE_FILE"
fi

# Refresh all three signal-9 modules
pkill -SIGRTMIN+9 waybar

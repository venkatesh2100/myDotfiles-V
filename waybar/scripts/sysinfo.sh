#!/bin/bash
# ~/.config/waybar/scripts/sysinfo.sh
# Outputs CPU % and RAM usage for waybar custom/sysinfo module.
# Returns empty string when collapsed so waybar hides the module.

STATE_FILE="/tmp/waybar-stats-expanded"

if [ ! -f "$STATE_FILE" ]; then
    echo '{"text": "", "tooltip": "", "class": "hidden"}'
    exit 0
fi

# CPU usage — average across all cores via /proc/stat
read_cpu() {
    local line
    read -r line < /proc/stat
    local vals=($line)
    # user nice system idle iowait irq softirq steal
    local idle=${vals[4]}
    local total=0
    for v in "${vals[@]:1}"; do (( total += v )); done
    echo "$idle $total"
}

prev=( $(read_cpu) )
sleep 0.5
curr=( $(read_cpu) )

delta_idle=$(( curr[0] - prev[0] ))
delta_total=$(( curr[1] - prev[1] ))
cpu_pct=$(( 100 * (delta_total - delta_idle) / delta_total ))

# RAM usage via /proc/meminfo
mem_total=$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo)
mem_avail=$(awk '/^MemAvailable:/ { print $2 }' /proc/meminfo)
mem_used=$(( mem_total - mem_avail ))
mem_used_mb=$(( mem_used / 1024 ))
mem_total_mb=$(( mem_total / 1024 ))
mem_pct=$(( 100 * mem_used / mem_total ))

# Pick CPU warning class
css_class="normal"
if   (( cpu_pct >= 90 )); then css_class="cpu-critical"
elif (( cpu_pct >= 70 )); then css_class="cpu-high"
fi

text=" ${cpu_pct}%  󰾆 ${mem_pct}%"
tooltip="CPU: ${cpu_pct}%\nRAM: ${mem_used_mb} MiB / ${mem_total_mb} MiB (${mem_pct}%)"

printf '{"text": "%s", "tooltip": "%s", "class": "%s"}\n' \
    "$text" "$tooltip" "$css_class"

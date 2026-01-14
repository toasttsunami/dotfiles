#!/usr/bin/env bash
# quick CPU% and MEM% reporter
# small delay for an accurate CPU sample
read -r cpu user nice system idle iowait irq softirq steal guest < /proc/stat
prev_idle=$idle
prev_total=$((user + nice + system + idle + iowait + irq + softirq + steal))
sleep 0.4
read -r cpu user nice system idle iowait irq softirq steal guest < /proc/stat
total=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle_diff=$((idle - prev_idle))
total_diff=$((total - prev_total))
if [ "$total_diff" -eq 0 ]; then
cpu_usage=0
else
cpu_usage=$(awk "BEGIN{printf \"%.0f\", (1 - $idle_diff/$total_diff) * 100}")
fi
mem_total_kb=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
mem_avail_kb=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)
if [ -z "$mem_total_kb" ] || [ "$mem_total_kb" -eq 0 ]; then
mem_usage=0
else
mem_usage=$(awk "BEGIN{printf \"%.0f\", (1 - $mem_avail_kb / $mem_total_kb) * 100}")
fi
printf "CPU: %s%% | MEM: %s%%" "$cpu_usage" "$mem_usage"

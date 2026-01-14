#!/usr/bin/env bash
# print a short battery string, prefer upower then sysfs
set -e
if command -v upower >/dev/null 2>&1; then
device=$(upower -e | grep -E 'BAT|battery' | head -n1)
[ -n "$device" ] || { echo "N/A"; exit 0; }
info=$(upower -i "$device")
perc=$(echo "$info" | awk '/percentage:/ {print $2}')
state=$(echo "$info" | awk '/state:/ {print $2}')
rate=$(echo "$info" | awk '/energy-rate:/ {print $2 $3}')
echo "${perc} (${state}${rate:+, ${rate}})"
exit 0
fi


# fallback to sysfs
batdir=$(ls /sys/class/power_supply/ 2>/dev/null | grep -E 'BAT|BAT0|BAT1' | head -n1)
if [ -n "$batdir" ]; then
capacity=$(cat /sys/class/power_supply/$batdir/capacity 2>/dev/null || echo "N/A")
status=$(cat /sys/class/power_supply/$batdir/status 2>/dev/null || echo "")
power_now_file="/sys/class/power_supply/$batdir/power_now"
watts=""
if [ -f "$power_now_file" ]; then
# power_now is usually in microwatts
p=$(cat "$power_now_file" 2>/dev/null || echo 0)
watts=$(awk "BEGIN{printf \"%.1fW\", $p/1000000}")
fi
if [ "$capacity" = "N/A" ]; then
echo "N/A"
else
if [ -n "$watts" ]; then
echo "${capacity}% (${status}, ${watts})"
else
echo "${capacity}% (${status})"
fi
fi
exit 0
fi


echo "N/A"

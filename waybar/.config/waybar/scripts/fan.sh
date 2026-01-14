#!/usr/bin/env bash

CPU_FAN=$(sensors | awk '/cpu_fan:/ {print $2}')
GPU_FAN=$(sensors | awk '/gpu_fan:/ {print $2}')

CPU_FAN=${CPU_FAN:-0}
GPU_FAN=${GPU_FAN:-0}

CLASS="normal"
((CPU_FAN > 4000)) && CLASS="high"

echo "{\"text\":\"󰻠 ${CPU_FAN}RPM 󰍛 ${GPU_FAN}RPM\",\"class\":\"$CLASS\"}"

#!/usr/bin/env bash

cpu=$(top -l 2 -n 0 -s 1 | grep "CPU usage" | tail -n 1 | sed 's/CPU usage: \([0-9.]*\)% sys.*/\1 + \2/' | bc 2>/dev/null)
cpu_int=$(printf "%.0f" "${cpu:-0}" 2>/dev/null)
batt=$(pmset -g batt | sed -n 's/.*[[:space:]]\([0-9]*\)%;.*/\1/p' | head -n 1)

python3 - "${cpu_int:-?}" "${batt:-?}" <<'EOF'
import sys

cpu, batt = sys.argv[1], sys.argv[2]
cpu_icon = chr(0xF0EE0)

if batt.isdigit():
  level = int(bat) // 10
  if level >= 10:
    batt_icon = chr(0xF0079)
  elif level <= 0:
    batt_icon = chr(0xF008E)
  else:
    batt_icon = chr(0xF0079 + level)
  batt_text = f"{batt}%"

print(f"{cpu_icon} {cpu}% {batt_icon} {batt_text}", end="")
EOF

#!/usr/bin/env bash

cpu=$(top -l 2 -n 0 -s 1 2>/dev/null | awk '/CPU usage/ {gsub("%", "", $3); gsub("%", "", $5); v = $3 + $5} END {if (v != "") printf "%.0f", v}')
batt=$(pmset -g batt 2>/dev/null | sed -n 's/.*[[:space:]]\([0-9]*\)%;.*/\1/p' | head -n 1)

python3 - "${cpu:-?}" "${batt:-?}" <<'EOF'
import sys

cpu, batt = sys.argv[1], sys.argv[2]
cpu_icon = chr(0xF0EE0)

parts = []

if cpu.isdigit():
  parts.append(f"{cpu_icon} {cpu}%")

if batt.isdigit():
  level = int(batt) // 10
  if level >= 10:
    batt_icon = chr(0xF0079)
  elif level <= 0:
    batt_icon = chr(0xF008E)
  else:
    batt_icon = chr(0xF0079 + level)
  parts.append(f"{batt_icon} {batt}%")

print(" ".join(parts), end="")
EOF

#!/usr/bin/env bash
# One-screen host triage: identity, load, memory, disk, top consumers.
# Linux-first; degrades gracefully on macOS.
set -uo pipefail

line(){ printf '%s\n' "────────────────────────────────────────────"; }

line
printf 'HOST     %s\n' "$(hostname)"
printf 'KERNEL   %s\n' "$(uname -sr)"
printf 'UPTIME  %s\n' "$(uptime | sed 's/^ *//')"
line

echo "MEMORY"
if command -v free >/dev/null; then
  free -h
else  # macOS
  vm_stat | head -6
fi
line

echo "DISK (>=80% flagged)"
df -h -x tmpfs -x devtmpfs 2>/dev/null || df -h
df -h 2>/dev/null | awk 'NR>1 && $5+0>=80 {print "  ⚠ "$6" at "$5}'
line

echo "TOP 5 — CPU"
ps aux --sort=-%cpu 2>/dev/null | head -6 || ps aux -r | head -6
line

echo "TOP 5 — MEMORY"
ps aux --sort=-%mem 2>/dev/null | head -6 || ps aux -m | head -6
line

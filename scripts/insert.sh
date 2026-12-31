#!/bin/bash

emoji="${1:-}"
[[ -n $emoji ]] || exit

printf '%s' "$emoji" | wl-copy --type text/plain --sensitive --foreground &
copy_pid=$!

sleep 0.15
hyprctl dispatch 'o.universal_paste' >/dev/null 2>&1 || wtype -M shift -k Insert -m shift
sleep 0.2

kill "$copy_pid" 2>/dev/null || true

#!/usr/bin/env bash
set -euo pipefail

config="/home/$USER/dotfiles/i3/config"

awk '
  $1 == "bindsym" && $0 ~ / exec / {
    key=$2
    sub(/.* exec /, "", $0)
    cmd=$0
    gsub(/^[[:space:]]+|[[:space:]]+$/, "", cmd)
    printf "%s :: %s\n", key, cmd
  }
' "$config" | rofi -dmenu -p "i3 exec binds" >/dev/null

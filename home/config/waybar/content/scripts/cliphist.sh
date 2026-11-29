#!/usr/bin/env bash
#   ____ _ _       _     _     _
#  / ___| (_)_ __ | |__ (_)___| |_
# | |   | | | '_ \| '_ \| / __| __|
# | |___| | | |_) | | | | \__ \ |_
#  \____|_|_| .__/|_| |_|_|___/\__|
#           |_|
#
# NixOS port of ML4W's ml4w-cliphist (rofi + cliphist clipboard manager)
#
#   no argument : pick an entry, copy it to the clipboard
#   d           : pick an entry, delete it from the history
#   w           : wipe the whole history

set -euo pipefail

case "${1:-}" in
    d)
        selected=$(cliphist list | rofi -dmenu -i -p "Delete")
        [ -z "$selected" ] && exit 0
        echo "$selected" | cliphist delete
        ;;
    w)
        cliphist wipe
        ;;
    *)
        selected=$(cliphist list | rofi -dmenu -i -p "Clipboard")
        [ -z "$selected" ] && exit 0
        echo "$selected" | cliphist decode | wl-copy
        ;;
esac

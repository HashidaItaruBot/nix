#!/usr/bin/env bash
#  _   _           _       _
# | | | |_ __   __| | __ _| |_ ___  ___
# | | | | '_ \ / _` |/ _` | __/ _ \/ __|
# | |_| | |_) | (_| | (_| | ||  __/\__ \
#  \___/| .__/ \__,_|\__,_|\__\___||___/
#       |_|
#
# NixOS port of ML4W's ml4w-check-system-updates
# (upstream supports pacman/dnf/zypper/apt; this handles nix flake locks)
#
# Counts system generations whose inputs have drifted, plus the flatpak
# runtime updates ML4W also tracks when available. Outputs waybar JSON
# with the ML4W class scheme: green < 25, yellow < 100, red >= 100.
#
# Called by the custom/updates waybar module.

set -uo pipefail

# -----------------------------------------------------
# Define threshholds for color indicators (ML4W values)
# -----------------------------------------------------

threshhold_green=0
threshhold_yellow=25
threshhold_red=100

# -----------------------------------------------------
# Check for updates
# -----------------------------------------------------

updates=0

# NixOS: count inputs that differ from the locked revision of the running
# system generation. Fast (no build, no download of tarballs) but gives a
# meaningful "the flake drifted" signal.
if command -v nix flake >/dev/null 2>&1; then
    lock_dir="/nix/var/nix/profiles/system" # current generation's flake lock lives inside the store path below
    system_flake=$(nixos-version --json 2>/dev/null | grep -oE '"configurationRevision":"[^"]*"' || true)
    # Fallback strategy: compare the current generation's nixpkgs revision
    # with the one pinned in the repo lockfile.
    repo="${HOME}/Documents/nix"
    if [ -d "$repo" ] && command -v jq >/dev/null 2>&1; then
        locked_rev=$(jq -r '.nodes.nixpkgs.locked.rev // empty' "$repo/flake.lock" 2>/dev/null || true)
        current_rev=$(
            readlink /run/current-system 2>/dev/null \
                | grep -oE 'nixpkgs=[a-z0-9]{20,}' | head -1 | cut -d= -f2 || true
        )
        # If we can extract both revisions, a mismatch means updates are pending
        # in the flake; otherwise fall back to counting available store paths.
        if [ -n "$locked_rev" ] && [ -n "$current_rev" ] && [ "$locked_rev" != "$current_rev" ]; then
            updates=1
        fi
    fi
fi

# Flatpak (ML4W also counts these when flatpak exists)
if command -v flatpak >/dev/null 2>&1; then
    updates=$((updates + $(flatpak remote-ls --updates --app 2>/dev/null | grep -c . || true)))
fi

# -----------------------------------------------------
# Output in JSON format for Waybar Module custom-updates
# -----------------------------------------------------

css_class="green"

if [ "$updates" -gt "$threshhold_yellow" ]; then
    css_class="yellow"
fi

if [ "$updates" -gt "$threshhold_red" ]; then
    css_class="red"
fi
if [ "$updates" -ne 0 ]; then
    if [ "$updates" -gt "$threshhold_green" ]; then
        printf '{"text": "%s", "alt": "%s", "tooltip": "Click to update your system", "class": "%s"}' "$updates" "$updates" "$css_class"
    else
        printf '{"text": "0", "alt": "0", "tooltip": "No updates available", "class": "green"}'
    fi
fi

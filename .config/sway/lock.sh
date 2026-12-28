#!/usr/bin/env bash

# Priority 0: Quickshell Caelestia-style lockscreen
if command -v quickshell &>/dev/null && [[ -f "$HOME/.config/quickshell/lock.qml" ]]; then
    exec quickshell -p "$HOME/.config/quickshell/lock.qml"
fi

# Gtklock provides the real password entry and session lock under Sway.
WALLPAPER="$HOME/Projects/Berserk/wallhaven-gw1mxd.png"
BLURRED_BG="/tmp/gtklock-bg.png"
LAYOUT="$HOME/.config/gtklock/layout.ui"
GTKLOCK_LAYOUT=""

if command -v magick &>/dev/null && [[ -r "$WALLPAPER" ]]; then
    if [[ ! -f "$BLURRED_BG" || "$WALLPAPER" -nt "$BLURRED_BG" ]]; then
        magick "$WALLPAPER" -filter Gaussian -resize 50% -blur 0x12 -resize 200% "$BLURRED_BG"
    fi
fi

if command -v gtklock &>/dev/null; then
    GTKLOCK_LAYOUT="$(mktemp /tmp/gtklock-layout.XXXXXX.ui)"
    trap 'rm -f "$GTKLOCK_LAYOUT"' EXIT

    UPTIME_INFO="$(uptime -p 2>/dev/null | sed -E 's/^up //; s/ days?/D/; s/ hours?/H/; s/ minutes?/M/')"
    [[ -n "$UPTIME_INFO" ]] || UPTIME_INFO="unknown"
    LOGIN_USER="$(id -un)"
    HOST_NAME="$(cat /etc/hostname 2>/dev/null)"
    [[ -n "$HOST_NAME" ]] || HOST_NAME="Sway"

    NETWORK_STATE="$(nmcli -t -f TYPE,STATE device 2>/dev/null | awk -F: '$2 == "connected" { if ($1 == "wifi") print "WI-FI"; else if ($1 == "ethernet") print "ETHERNET"; else print "ONLINE"; exit }')"
    [[ -n "$NETWORK_STATE" ]] || NETWORK_STATE="OFFLINE"
    BLUETOOTH_STATE="$(bluetoothctl show 2>/dev/null | awk '/Powered:/ { print ($2 == "yes" ? "ON" : "OFF"); exit }')"
    [[ -n "$BLUETOOTH_STATE" ]] || BLUETOOTH_STATE="OFF"

    BATTERY_INFO="AC POWER"
    for battery in /sys/class/power_supply/BAT*; do
        if [[ -r "$battery/capacity" ]]; then
            BATTERY_INFO="$(cat "$battery/capacity")%  $(cat "$battery/status" 2>/dev/null)"
            break
        fi
    done

    sed \
        -e "s|__UPTIME__|$UPTIME_INFO|g" \
        -e "s|__USERNAME__|$LOGIN_USER|g" \
        -e "s|__HOSTNAME__|$HOST_NAME|g" \
        -e "s|__NETWORK__|$NETWORK_STATE|g" \
        -e "s|__BLUETOOTH__|$BLUETOOTH_STATE|g" \
        -e "s|__POWER__|$BATTERY_INFO|g" \
        "$LAYOUT" > "$GTKLOCK_LAYOUT"

    gtklock --layout "$GTKLOCK_LAYOUT"
    exit $?
fi

# Keep a working lock path on systems where Gtklock is unavailable.
if command -v swaylock &>/dev/null; then
    LOCK_BG="$WALLPAPER"
    [[ -r "$BLURRED_BG" ]] && LOCK_BG="$BLURRED_BG"
    exec swaylock \
        --image "$LOCK_BG" \
        --scaling fill \
        --fade-in 0.2 \
        --clock \
        --timestr "%H:%M" \
        --datestr "%A, %d %B" \
        --font "CaskaydiaCove Nerd Font"
fi

exit 1

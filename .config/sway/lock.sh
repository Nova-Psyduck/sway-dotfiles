#!/usr/bin/env bash

WALLPAPER="$HOME/Projects/Berserk/wallhaven-gw1mxd.png"
BLURRED_BG="/tmp/gtklock-bg.png"

# Ensure blurred background matching SwayFX exists and is up to date
if command -v magick &>/dev/null; then
    if [[ ! -f "$BLURRED_BG" || "$WALLPAPER" -nt "$BLURRED_BG" ]]; then
        magick "$WALLPAPER" -filter Gaussian -resize 50% -blur 0x12 -resize 200% "$BLURRED_BG"
    fi
fi

# Priority 1: gtklock (supports native on-screen clickable Restart, Shutdown, and Media controls)
if command -v gtklock &>/dev/null; then
    exec gtklock
fi

# Priority 2: hyprlock (modern GPU-accelerated pill input & dynamic labels)
if command -v hyprlock &>/dev/null; then
    exec hyprlock
fi

# Fallback: swaylock without the circular indicator
LOCKIMG="/tmp/swaylock-img.png"

# Get now playing info from playerctl
SONG=$(playerctl metadata --format '{{title}}' 2>/dev/null)
ARTIST=$(playerctl metadata --format '{{artist}}' 2>/dev/null)

if [[ -n "$SONG" && -n "$ARTIST" ]]; then
    NOW_PLAYING="󰎆  $SONG  •  $ARTIST"
elif [[ -n "$SONG" ]]; then
    NOW_PLAYING="󰎆  $SONG"
else
    NOW_PLAYING=""
fi

# Common swaylock flags: hide the ugly circular indicator completely
SWAYLOCK_BASE_ARGS=(
    --no-unlock-indicator
    --scaling fill
    --fade-in 0.2
    --clock
    --timestr "%H:%M"
    --datestr "%A, %d %B"
    --font "CaskaydiaCove Nerd Font"
)

if [[ -n "$NOW_PLAYING" ]] && command -v magick &>/dev/null; then
    magick "$WALLPAPER" \
        -filter Gaussian -blur 0x12 \
        -gravity Center \
        -fill '#60191724' \
        -draw "roundrectangle 480,820 2080,900 20,20" \
        -font "CaskaydiaCove-Nerd-Font" \
        -pointsize 28 \
        -fill '#f6c177' \
        -gravity Center \
        -annotate +0+140 "$NOW_PLAYING" \
        "$LOCKIMG" \
    && swaylock -i "$LOCKIMG" "${SWAYLOCK_BASE_ARGS[@]}" \
    || swaylock -i "$WALLPAPER" "${SWAYLOCK_BASE_ARGS[@]}" --effect-blur 8x3
else
    swaylock -i "$WALLPAPER" "${SWAYLOCK_BASE_ARGS[@]}" --effect-blur 8x3
fi

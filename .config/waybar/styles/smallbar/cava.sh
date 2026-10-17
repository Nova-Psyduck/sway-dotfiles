#!/bin/bash

# Define files
PID_FILE="/tmp/cava_waybar.pid"
CONFIG_FILE="/tmp/polybar_cava_config"

cleanup() {
    pkill -P $$ 2>/dev/null
    rm -f "$CONFIG_FILE" "$PID_FILE"
}

trap cleanup EXIT TERM INT

# Kill old instances
pkill -9 -f "cava -p $CONFIG_FILE" 2>/dev/null

# Write cava config
echo "
[general]
bars = 6
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 8
" > "$CONFIG_FILE"

# Dictionary for bars
bar="⠀⡀⣀⣄⣤⣦⣶⣷⣿"
dict="s/;//g;"
for i in {0..8}; do
    dict="${dict}s/$i/${bar:$i:1}/g;"
done

# The "Zero/Empty" bar is the first character of your bar string
empty_bar="${bar:0:1}"
# Create a string of 6 empty bars to compare against
silent_line=$(printf "%0.s$empty_bar" {1..6})

# Run cava and process
cava -p "$CONFIG_FILE" | sed -u "$dict" | while read -r line; do
    # Remove any potential trailing spaces
    clean_line=$(echo "$line" | xargs)
    
    # If the line is NOT the silent_line, and NOT empty, show it
    if [[ "$clean_line" != "$silent_line" ]] && [[ -n "$clean_line" ]]; then
        echo "<span>[ $clean_line ]</span>"
    else
        # Output nothing so Waybar hides the module
        echo ""
    fi
done

#!/usr/bin/env bash

# Define the menu options
lock="Lock"
logout="Logout"
reboot="Reboot"
shutdown="Shutdown"

# Group the options and pipe them into Rofi
# Notice we are explicitly pointing to your powermeu.rasi theme file
options="$lock\n$logout\n$reboot\n$shutdown"
chosen="$(echo -e "$options" | rofi -dmenu -i -theme ~/.config/rofi/powermeu.rasi)"

# Execute the appropriate command based on the selection
case $chosen in
$lock)
  "$HOME/.config/sway/lock.sh"
  ;;
$logout)
  swaymsg exit 2>/dev/null || loginctl terminate-user "$USER"
  ;;
$reboot)
  systemctl reboot
  ;;
$shutdown)
  systemctl poweroff
  ;;
esac

#!/usr/bin/env bash

tag="brightness_notif"

send_notification() {
  brightness=$(brightnessctl -m | cut -d, -f4 | tr -d '%')
  dunstify -a "Brightness" -u low -i display-brightness-symbolic \
    -h string:x-dunst-stack-tag:$tag \
    -h int:value:"$brightness" "Brightness" "${brightness}%"
}

case $1 in
up)
  brightnessctl set +5%
  send_notification
  ;;
down)
  brightnessctl set 5%-
  send_notification
  ;;
esac

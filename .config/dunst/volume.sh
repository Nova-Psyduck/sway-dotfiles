#!/usr/bin/env bash

tag="volume_notif"

get_volume() {
  pamixer --get-volume
}

is_mute() {
  pamixer --get-mute
}

send_notification() {
  volume=$(get_volume)
  if [ "$(is_mute)" = "true" ]; then
    dunstify -a "Volume" -u low -i audio-volume-muted \
      -h string:x-dunst-stack-tag:$tag \
      -h int:value:0 "Volume" "Muted"
  else
    # Sends integer value to render your configured #ef934d progress bar
    dunstify -a "Volume" -u low -i audio-volume-high \
      -h string:x-dunst-stack-tag:$tag \
      -h int:value:"$volume" "Volume" "${volume}%"
  fi
}

case $1 in
up)
  pamixer -u
  pamixer -i 5 --allow-boost
  send_notification
  ;;
down)
  pamixer -u
  pamixer -d 5
  send_notification
  ;;
mute)
  pamixer -t
  send_notification
  ;;
esac

#!/usr/bin/env bash
# Needs wf-recorder, slurp, killall
set -euo pipefail

# Options
stop='     stop recording'
area='󰩭 +  area (no audio)'
screen='󰹑 +  screen (no audio)'
screen_audio='󰹑 +  screen with audio'

function run_rofi_selection() {
  echo -e "$stop\n$area\n$screen\n$screen_audio" | rofi -dmenu -p "Screen Recording Action>"
}

function main() {
  chosen="$(run_rofi_selection)"
  out="$HOME/Pictures/record-$(date +'%Y-%m-%d--%H-%M-%S.mp4')"
  case "$chosen" in
    "$stop")          killall -s SIGINT wf-recorder && dunstify '[Screenrecorder] SIGINT sent!' ;;
    "$area")          wf-recorder -f "$out" -g "$(slurp)" ;;
    "$screen")        wf-recorder -f "$out" ;;
    "$screen_audio")  wf-recorder --audio -f "$out" ;;
  esac
}

main

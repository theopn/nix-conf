#!/usr/bin/env bash
# Needs grimshot
set -euo pipefail

# Options
area_cp=' area (clipboard)'
area='󰩭 area'
#window=' window'
screen='󰹑 screen'
#color='󰴱 color picker'

function run_rofi_selection() {
  echo -e "$area_cp\n$area\n$screen" | rofi -dmenu -p "Screenshot Type>" -mesg "Path: ~/Pictures"
}

# window capture does not work in Niri, and I do not know which package provides ppm in NixOS
function main() {
  chosen="$(run_rofi_selection)"
  case $chosen in
    "$area_cp") grimshot --notify copy area ;;
    "$area")    grimshot --notify save area ;;
    #"$window")  grimshot --notify save window ;;
    "$screen")  grimshot --notify save screen ;;
    #"$color")   notify-send "$(grim -g "$(slurp -p)" -t ppm - | magick - -format '%[pixel:p{0,0}]' txt:-)" ;;
  esac
}
main

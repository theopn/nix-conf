#!/usr/bin/env bash
set -euo pipefail

bar_color="#ebcb8b"

function get_brightness() {
  max=$(brightnessctl max)
  current=$(brightnessctl get)
  echo $(( (current * 100 + max / 2) / max ))

  # Followning only works in the Git version
  # (or Fedora, whose maintainer ships the Git version).
  # The last commit is from December 2024 and release (0.5.1) is from Feb 2020,
  # and nixpkgs just grabs the latest release.
  # Keep an eye on: https://github.com/NixOS/nixpkgs/blob/master/pkgs/by-name/br/brightnessctl/package.nix
  #brightnessctl get --percentage
}

function show_brightness_notif() {
  brightness=$(get_brightness)
  if [[ "$brightness" -le 25 ]]; then
    icon="󰃞 "
  elif [[ "$brightness" -le 50 ]]; then
    icon="󰃟 "
  elif [[ "$brightness" -le 75 ]]; then
    icon="󰃝 "
  else
    icon="󰃠 "
  fi

  dunstify --timeout=1000 --replace=696969 -u low         \
    "$icon Brightness: $brightness%"                      \
    -h int:value:"${brightness}" -h string:hlcolor:"${bar_color}"

}

# $1 or (:-) empty string so that fallback can be reached
case "${1:-}" in
  up)   brightnessctl set +5% ;;
  down) brightnessctl set 5%- ;;
  *)    echo "No argument specified" ;;
esac

show_brightness_notif

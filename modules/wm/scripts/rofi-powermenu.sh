#!/usr/bin/env bash
set -euo pipefail

# Revised from https://github.com/adi1090x/rofi/tree/master/files/powermenu

# Options
shutdown='   shutdown'
reboot=' 󰜉  reboot'
lock='   lock'
suspend=' 󰤄  suspend'
logout=' 󰗼  logout'
yes='   yes'
no=' 󰜺  no'

shutdown_cmd='systemctl poweroff'
suspend_cmd='systemctl suspend'
reboot_cmd='systemctl reboot'
lock_cmd='swaylock -f'
exit_wm_cmd='niri msg action quit'

function run_rofi_selection() {
  echo -e "$lock\n$suspend\n$logout\n$reboot\n$shutdown" | rofi -dmenu  \
      -p "󰐦 "                                                           \
      -mesg "Uptime: $(uptime)"
}

function run_rofi_confirmation() {
  echo -e "$yes\n$no" | rofi  \
    -theme-str 'window {location: center; anchor: center; fullscreen: false; width: 250px;}' \
    -theme-str 'mainbox {children: [ "message", "listview" ];}' \
    -theme-str 'listview {columns: 2; lines: 1;}' \
    -theme-str 'element-text {horizontal-align: 0.5;}' \
    -theme-str 'textbox {horizontal-align: 0.5;}' \
    -dmenu \
    -p 'Confirmation' \
    -mesg 'Are you Sure?'
}

function confirm_then_run() {
  selected="$(run_rofi_confirmation)"
  if [[ "$selected" == "$yes" ]]; then
    if [[ $1 == '--shutdown' ]]; then
      $shutdown_cmd
    elif [[ $1 == '--reboot' ]]; then
      $reboot_cmd
    elif [[ $1 == '--logout' ]]; then
      $exit_wm_cmd
    fi
  else
    exit 0
  fi
}

function main() {
  chosen="$(run_rofi_selection)"
  case $chosen in
    "$lock") $lock_cmd ;;
    "$shutdown") confirm_then_run --shutdown ;;
    "$reboot") confirm_then_run --reboot ;;
    "$suspend") $suspend_cmd ;;  # no confirmation
    "$logout") confirm_then_run --logout ;;
  esac
}
main

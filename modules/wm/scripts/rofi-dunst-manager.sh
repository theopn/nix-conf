#!/usr/bin/env bash
# Requires: rofi, dunstctl, jq, pgrep, awk, sed
set -euo pipefail

function replace_special_char() {
  # replace & < > since Rofi throws Pango error with them
  echo "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'
}

function get_notif_list() {
  local uptime; uptime=$(awk '{print $1}' /proc/uptime)

  echo "$HIST_JSON" | jq -r --arg uptime "$uptime" '
  .data[0][] |
    (($uptime | tonumber) - (.timestamp.data / 1000000)) as $age |
    (
      if $age < 60 then "\($age | floor)s"
      elif $age < 3600 then "\($age / 60 | floor)m"
      elif $age < 86400 then "\($age / 3600 | floor)h"
      else "\($age / 86400 | floor)d"
      end
    )
    as $time |
      "<span size=\"small\">[\($time)]</span> <b>\(.appname.data | @html)</b>: \(.summary.data | gsub("\n"; " ") | @html)"
  '
}

function set_shell_var() {
  echo "$HIST_JSON" | jq -r --argjson idx "$1" '
  .data[0][$idx] |
    "ID=\(.id.data) APP=\(.appname.data | @sh) SUMMARY=\(.summary.data | @sh) BODY=\(.body.data | @sh) URGENCY=\(.urgency.data | @sh)"
  '
}

function warn_dunst_duplicate_id() {
  echo -e "gotcha\nback" | rofi -dmenu  --markup-rows           \
    -theme-str 'mainbox {children: [ "message", "listview" ];}' \
    -theme-str 'listview {columns: 2; lines: 1;}'               \
    -theme-str 'textbox {horizontal-align: 0.5;}'               \
    -theme-str 'element-text {horizontal-align: 0.5;}'          \
    -mesg '[FYI] Dunst will pick the <i>oldest</i> notification with the same ID, which might not be this one.'
}

##### main execution #####

if ! pgrep -x "dunst" > /dev/null && ! pgrep -x ".dunst-wrapped" > /dev/null; then
  # -modi run to prevent loading other plugins
  rofi -modi run -e 'Dunst not running :(' \
    -theme-str 'window {height: 150px; width: 400px;}' \
    -theme-str 'textbox {horizontal-align: 0.5; vertical-align: 0.5;}'
  exit 1
fi

while true; do
  HIST_JSON=$(dunstctl history)

  # -format i to return index as an output instead of str
  # -i for case insensitivity
  # -no-custom so that Rofi doesn't return whatever I typed and doesn't match anything
  idx=$(get_notif_list | rofi -dmenu -p "History>" -markup-rows -format i -i -no-custom  \
    -mesg "<span size=\"small\">ESC to quit</span>"     \
    -theme-str 'window {height: 800px; width: 800px;}'  \
    -theme-str 'listview {columns: 1;}'                 \
    -theme-str 'textbox {horizontal-align: 0.5;}'       \
  ) || true
  # Exit if no selection
  [[ -z "$idx" ]] && exit 0

  # set variables with jq
  eval "$(set_shell_var "$idx")"

  msg="<b>App:</b> $(replace_special_char "$APP")
<b>ID:</b> $ID | <b>Urgency:</b> $URGENCY
<b>Summary:</b> $(replace_special_char "$SUMMARY")
$(replace_special_char "$BODY")
  "
  action=$(echo -e "back\ndelete\ndisplay" | rofi -dmenu -p ">" \
    -mesg "$msg" \
    -markup-rows \
    -theme-str 'mainbox {children: [ "message", "listview" ];}' \
    -theme-str 'listview {columns: 3; lines: 1;}'               \
) || true

  if [[ -z "$action" ]]; then
    exit 0
  elif [[ "$action" == "delete" ]]; then
    warn_confirm=$(warn_dunst_duplicate_id) || true
    [[ "$warn_confirm" == "gotcha" ]] && dunstctl history-rm "$ID"
  elif [[ "$action" == "display" ]]; then
    warn_confirm=$(warn_dunst_duplicate_id) || true
    [[ "$warn_confirm" == "gotcha" ]] && dunstctl history-pop "$ID"
  fi

done

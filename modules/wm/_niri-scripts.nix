{ pkgs, ... }:

# I prefix all the custom scripts with theo-
#       so that I can easily get auto-suggestion
#       + doesn't ever conflict with existing binary names.
# I swear I'm not a narcissist.
{

  ##### Powermenu script (Mod+Shift+P) #####
  theo-rofi-powermenu = pkgs.writeShellApplication {
    name = "theo-rofi-powermenu";
    runtimeInputs = with pkgs; [ rofi swaylock ];
    text = builtins.readFile ./scripts/rofi-powermenu.sh;
  };

  ##### Screenshot using grimshot (Prtsc) #####
  theo-rofi-screenshot = pkgs.writeShellApplication {
    name = "theo-rofi-screenshot";
    runtimeInputs = with pkgs; [ rofi grim slurp sway-contrib.grimshot ];
    text = builtins.readFile ./scripts/rofi-screenshot.sh;
  };

  ##### Screen recording using wf-recorder (Ctrl+Prtsc) #####
  theo-rofi-screenrecord = pkgs.writeShellApplication {
    name = "theo-rofi-screenrecord";
    runtimeInputs = with pkgs; [ rofi wf-recorder slurp killall dunst ];
    text = builtins.readFile ./scripts/rofi-screenrecord.sh;
  };

  ##### brightnessctl + dunst progress bar #####
  theo-brightness-ctrl = pkgs.writeShellApplication{
    name = "theo-brightness-ctrl";
    runtimeInputs = with pkgs; [ brightnessctl dunst ];
    text = ''
      bar_color="#ebcb8b"

      # brightnessctl get --percentage is only avilable in Git version,
      # and they haven't done a release since 2024...
      function get_brightness() {
        max=$(brightnessctl max)
        current=$(brightnessctl get)
        echo $(( (current * 100 + max / 2) / max ))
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
          -h int:value:"''${brightness}" -h string:hlcolor:"''${bar_color}"

      }

      case $1 in
        up)   brightnessctl set +5% ;;
        down) brightnessctl set 5%- ;;
        *)    echo "No argument specified" ;;
      esac

      show_brightness_notif
  '';
  };

  ##### wpctl + dunst progress bar #####
  theo-volume-ctrl = pkgs.writeShellApplication {
    name = "theo-volume-ctrl";
    runtimeInputs = with pkgs; [ wireplumber dunst gawk ];
    text = ''
      bar_color="#88c0d0"
      function get_volume() {
        wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2 * 100)}'
      }
      function get_mute() {
        wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print ($3 == "[MUTED]" ? "yes" : "no")}'
      }
      function show_volume_notif() {
        volume=$(get_volume)
        mute=$(get_mute)
        if [[ $volume -eq 0 ]] || [[ $mute == "yes" ]] ; then
          volume_icon="󰖁  MUTED"
        elif [[ $volume -lt 50 ]]; then
          volume_icon="󰖀 "
        else
          volume_icon="󰕾 "
        fi
        dunstify --timeout=1000 --replace=6969 -u low         \
          "$volume_icon Volume: ''${volume}%"                 \
          -h int:value:"''${volume}" -h string:hlcolor:"''${bar_color}"
      }
      case $1 in
        up)   wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ ;;
        down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
        mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
        *)    echo "No argument specified" ;;
      esac
      show_volume_notif
    '';
  };

  ##### better cliphist history manager (Mod+Shift+V) #####
  theo-cliphist-manager = pkgs.writeShellApplication {
    name = "theo-cliphist-manager";
    runtimeInputs = with pkgs; [ cliphist wl-clipboard coreutils gawk gnused ];
    text = builtins.readFile ./scripts/theo-cliphist-manager.sh;
  };

}

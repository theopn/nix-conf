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
    text = builtins.readFile ./scripts/brightness-ctrl.sh;
  };

  ##### wpctl + dunst progress bar #####
  theo-volume-ctrl = pkgs.writeShellApplication {
    name = "theo-volume-ctrl";
    runtimeInputs = with pkgs; [ wireplumber dunst gawk ];
    text = builtins.readFile ./scripts/volume-ctrl.sh;
  };

  ##### better cliphist history manager (Mod+Shift+V) #####
  theo-cliphist-manager = pkgs.writeShellApplication {
    name = "theo-cliphist-manager";
    runtimeInputs = with pkgs; [ cliphist wl-clipboard coreutils gawk gnused ];
    text = builtins.readFile ./scripts/theo-cliphist-manager.sh;
  };

}

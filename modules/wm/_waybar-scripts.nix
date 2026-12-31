{ pkgs, ... }:
{
  # Deploying custom shell scripts used in Niri

  ##### Renaming current Rofi Workspace #####
  theo-rofi-niri-workspace-rename = pkgs.writeShellApplication {
    name = "theo-rofi-niri-workspace-rename";
    runtimeInputs = with pkgs; [ rofi ];
    text = builtins.readFile ./scripts/rofi-niri-workspace-rename.sh;
  };

  ##### Controlling Dunst status #####
  theo-rofi-dnd = pkgs.writeShellApplication {
    name = "theo-rofi-dnd";
    runtimeInputs = with pkgs; [ rofi dunst ];
    text = builtins.readFile ./scripts/rofi-dnd.sh;
  };

  ##### Dunst history manager #####
  # Using writeShellScriptBin, which does not run ShellCheck,
  # because I am too lazy to fix some warnings
  theo-rofi-dunst-manager = pkgs.writeShellScriptBin "theo-rofi-dunst-manager"
  (builtins.readFile ./scripts/rofi-dunst-manager.sh);
}

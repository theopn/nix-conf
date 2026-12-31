{ pkgs, ... }:
{
  # Deploying custom shell scripts used in Niri

  ##### Renaming current Rofi Workspace #####
  # I'm using writeShellScriptBin because why not.
  # It's more flexible (doesn't enforce ShellCheck) but less safe cousin of writeShellApplication.
  # Use it if you genuinely can't be bothered to refactor the script
  theo-rofi-niri-workspace-rename =
    pkgs.writeShellScriptBin "theo-rofi-niri-workspace-rename"
      (builtins.readFile ./scripts/rofi-niri-workspace-rename.sh);

  ##### Controlling Dunst status #####
  theo-rofi-dnd = pkgs.writeShellApplication {
    name = "theo-rofi-dnd";
    runtimeInputs = with pkgs; [ rofi dunst ];
    text = builtins.readFile ./scripts/rofi-dnd.sh;
  };

  ##### Dunst history manager #####
  theo-rofi-dunst-manager = pkgs.writeShellApplication {
    name = "theo-rofi-dunst-manager";
    runtimeInputs = with pkgs; [ rofi dunst jq gawk gnused ];
    text = builtins.readFile ./scripts/rofi-dunst-manager.sh;
  };
}

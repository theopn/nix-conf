{ inputs, ... }:
{
  flake.modules.homeManager.neovide = { pkgs, lib, dot, ... }:
  # I don't know what's the good way to handle this,
  # but yeah, this is the best I could come up with.
  # This does lose the whole point of `dot` function
  # because it can only reference `inputs.dotfiles` and not `local_dotfiles`,
  # but it is what it is.
  # I mean, it's just Neovide
  let
    isLinux = pkgs.stdenv.hostPlatform.isLinux;
  in {
    programs.neovide = lib.mkIf isLinux {
      enable = true;
      settings = lib.recursiveUpdate
        (fromTOML (builtins.readFile
          "${inputs.dotfiles}/neovide/.config/neovide/config.toml"))
        {
          # frame = "transparent" forces client-side decorations in Niri
          frame = "full";
        };
    };

    home.packages = lib.mkIf (!isLinux) [ pkgs.neovide ];
    home.file = lib.mkIf (!isLinux) (dot "neovide");
  };
}

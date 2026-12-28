{
  flake.modules.homeManager.zsh = { dot, ... }: {
    # package supplied by the global NixOS zsh (or macOS zsh)
    home.file = dot "zsh";
  };
}

# keep programs.zsh.enable in the NixOS settings, which generates `/etc/zsh*`.


# Previous config before the great merge between nix and dotfiles
# {
#   flake.modules.homeManager.zsh = {
#     programs.zsh = {
#       enable = true;
#
#       defaultKeymap = "viins";
#
#       enableCompletion = true;
#       autosuggestion.enable = true;
#       syntaxHighlighting.enable = true;
#
#       history = {
#         size = 10000;
#         save = 10000;
#         share = true;
#       };
#
#       shellAliases = {
#         cl = "clear";
#
#         ...
#       };
#
#       initContent = ''
#         autoload -z edit-command-line
#         zle -N edit-command-line
#         bindkey "^X^E" edit-command-line
#
#         mkcd() { mkdir -p $1; cd $1 }
#
#         ...
#       '';
#     };
#
#   };  # flake module ends
# }
#

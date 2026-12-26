{
  flake.modules.homeManager.lf = { pkgs, dot, ... }: {
    home.packages = with pkgs; [
      lf

      # used by the previewer script in dotfiles
      poppler-utils  # pdftotext
      chafa          # if for some reason I'm using non-Kitty
    ];

    # source from my dotfiles repo
    home.file = dot "lf";
  };
}


# Before adopting the hybrid module design, I had something like:
# {
#   flake.modules.homeManager.lf = { pkgs, ... }:
#
#   let
#     previewer = pkgs.writeShellScriptBin "pv.sh" ''
#       file="$1"
#       ...
#     '';
#
#     cleaner = pkgs.writeShellScriptBin "cleaner.sh" ''
#       ...
#     '';
#
#   in
#   {
#     home.packages = with pkgs; [
#       poppler-utils  # pdftotext
#     ];
#
#     xdg.configFile."lf/icons".source = ./lf/icons;
#
#     programs.lf = {
#       enable = true;
#
#       settings = {
#         preview = true;
#         ...
#       };
#
#       commands = {
#         unarchive = ''
#           ''${{
#             set -f
#             case "$f" in
#                 *.tar.bz|*.tar.bz2|*.tbz|*.tbz2) tar xjvf $f;;
#                 *.tar.gz|*.tgz) tar xzvf $f;;
#                 *.tar.xz|*.txz) tar xJvf $f;;
#                 *.zip) unzip $f;;
#                 *.rar) unrar x $f;;
#                 *.7z) 7z x $f;;
#                 *) echo "Unsupported format" ;;
#             esac
#           }}
#         '';
#
#           ...
#
#       keybindings = {
#         "gs" = "!git status";
#         "DD" = "trash";
#         "i" = "$ ${previewer}/bin/pv.sh $f | less -R";
#
#           ...
#       };
#
#       extraConfig = ''
#         set previewer ${previewer}/bin/pv.sh
#         set cleaner ${cleaner}/bin/cleaner.sh
#
#         # Unbinds default bindings to use as prefixes
#         map e
#         map m
#         map f
#
#         ...
#
#       '';
#     };
#
#   };  # flake module ends
# }

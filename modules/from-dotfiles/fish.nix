{
  flake.modules.homeManager.fish = { pkgs, dot, ... }: {
    home.packages = [ pkgs.fish ];

    home.file = dot "fish";
  };
}

# {
#   flake.modules.homeManager.fish = {
#
#     programs.fish = {
#       enable = true;
#
#       shellAbbrs = {
#         cl = "clear";
#
#         # used in the `multicd` function below
#         dotdot = {
#           regex = "^\\.\\.+$";
#           function = "multicd";
#         };
#       };
#
#       # Non-expanding aliases like traditional shell.
#       # long command can go here to declutter the terminal.
#       shellAliases = {
#         l = "eza --color=auto --icons=auto  --long --all --header --time-style=long-iso";
#       };
#
#       functions = {
#         multicd = {
#             description = ".. to cd .., ... to cd ../.., etc.";
#             body = ''
#               echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)
#             '';
#         };
#
#       interactiveShellInit = ''
#         fish_vi_key_bindings
#         set fish_cursor_default block
#         set fish_cursor_insert line
#         set fish_cursor_replace_one underscore
#         set fish_cursor_visual block
#         set fish_vi_force_cursor
#       '';
#     };
#
#   };  # flake module ends
# }

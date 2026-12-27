{
  flake.modules.homeManager.git = { pkgs, dot, ... }: {
    home.packages = with pkgs; [
      git git-filter-repo
    ];

    home.file = dot "git";
  };
}

# pre-dotfiles merge looked something like:
# {
#   flake.modules.homeManager.git = { pkgs, ... }: {
#
#     home.packages = with pkgs; [
#       git-filter-repo
#     ];
#
#     programs.git = {
#       enable = true;
#
#       settings = {
#         user = {
#           name  = "Theo Park";
#           ...
#       };
#
#       ignores =[
#         ".DS_Store"
#           ...
#       ];
#     };
#
#   };  # flake module ends
# }

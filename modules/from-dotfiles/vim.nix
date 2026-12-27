{
  flake.modules.homeManager.vim = { pkgs, dot, ... }: {
    home.packages = with pkgs; [
      vim
    ];

    home.file = dot "vim";
  };
}

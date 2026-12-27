{
  flake.modules.homeManager.tmux = { pkgs, dot, ... }: {
    home.packages = with pkgs; [
      tmux
    ];

    home.file = dot "tmux";
  };
}

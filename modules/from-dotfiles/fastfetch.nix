{
  flake.modules.homeManager.fastfetch = { pkgs, dot, ... }: {
    home.packages = with pkgs; [
      fastfetch
    ];

    home.file = dot "fastfetch";
  };
}

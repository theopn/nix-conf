{
  flake.modules.homeManager.starship = { pkgs, dot, ... }: {
    home.packages = with pkgs; [
      starship
    ];

    home.file = dot "starship";
  };
}

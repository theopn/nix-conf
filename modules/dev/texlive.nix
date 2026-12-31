{
  flake.modules.homeManager.texlive = { pkgs, ... }: {
    home.packages = [
      (pkgs.texliveSmall.withPackages (ps: with ps; [
        # compilation
        latexmk luatex synctex

        biblatex biblatex-apa biber
        csquotes
        apa7 scalerel threeparttable endfloat

        amsmath amstex amsfonts
        enumitem minted soul hyperref framed
        tcolorbox ps.import xcolor
        geometry titlesec

        forest

        algorithms
        # algpseudocodex dependencies
        algpseudocodex algorithmicx fifo-stack varwidth
        kvoptions etoolbox tabto-ltx totcount tikzmark

        # font related
        courier charter
        sourcesanspro sourcecodepro sourceserifpro ly1
        fontawesome
      ]))

      # lsp
      pkgs.texlab
    ];
  };
}

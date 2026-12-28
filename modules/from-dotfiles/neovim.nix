{
  flake.modules.homeManager.neovim = { pkgs, dot, ... }: {
    home.packages = with pkgs; [
      neovim tree-sitter
      wl-clipboard

      # also needs
      # - clangd (clang-tools)
      # - python-lsp-server
      # - cargo
      # - texlive
      # which are all installed elsewhere
      bash-language-server
      lua-language-server
      nixd
    ];

    home.file = dot "nvim";
  };
}

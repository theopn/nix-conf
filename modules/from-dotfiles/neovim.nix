{
  flake.modules.homeManager.neovim = { pkgs, dot, ... }: {
    home.packages = with pkgs; [
      neovim tree-sitter

      # also needs
      # - clangd (clang-tools)
      # - python-lsp-server
      # - cargo
      # - texlive
      # which are all installed elsewhere
      bash-language-server
      lua-language-server
      nixd
    ] ++ lib.optionals stdenv.hostPlatform.isLinux [
      wl-clipboard
    ];

    home.file = dot "nvim";
  };
}

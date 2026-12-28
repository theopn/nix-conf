{
  flake.modules.homeManager.python = { pkgs, ... }: {
    home.packages = [
      (pkgs.python3.withPackages (ps: with ps; [
        python-lsp-server
        # enabled plugins in dotfiles/nvim/plugin/lspconfig.lua
        flake8 python-lsp-black pylsp-mypy
      ]))
    ];
  };
}

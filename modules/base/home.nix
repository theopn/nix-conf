{
  # fallthrough packages, variables, and home-manager settings
  flake.modules.homeManager.home-base = { pkgs, lib, config, ... }: {
    xdg.enable = true;

    home.packages = with pkgs; [
      # tools
      hugo
      openconnect
      qemu
      tree
      wget

      # media
      exiftool
      ffmpeg
      figlet
      imagemagick
      pandoc

      # dev
      nodejs_24
      (python3.withPackages (ps: with ps; [
        python-lsp-server flake8 python-lsp-black pylsp-mypy
      ]))
      #r
      cargo rustc
      clang-tools
      sqlite

      # they have their own home-manager module, which I usually prefer
      # however, my shell config is managed by dotfiles repository, meaning
      # home-manager cannot do all the little silent shell integration stuff
      # it does (e.g., ripgrep does not parse config unless
      # RIPGREP_CONFIG_PATH is set). So it's better to use install them as packages,
      # and have my shell config deal with their initialization, integration, etc.
      bat
      btop
      eza
      fd
      fzf
      keychain
      ripgrep
      zoxide

      # Horrible name, but platformio = platformio-chrootenv = FHS wrapper for Linux
      # Configuring udev rule doesn't seem to be necessary as long as `dialout` group is set
      # https://docs.platformio.org/en/stable//core/installation/udev-rules.html
      # I am not sure if I will ever use this again after CS489
      #(if stdenv.isLinux then platformio else platformio-core)
    ];


    # Since I started to manage my zsh config with traditional Dotfiles,
    # these variables have no effects. Set them in .zshenv.
    # home.sessionVariables = {
    #   XDG_SCREENSHOTS_DIR = "${config.home.homeDirectory}/Pictures";
    #   XDG_PICTURES_DIR = "${config.home.homeDirectory}/Pictures";
    #
    #   THEOSHELL_TRASH_DIR = "${config.xdg.dataHome}/theoshell/trash";
    # };


    programs.man.generateCaches = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin false;
    programs.home-manager.enable = true;

    home.stateVersion = "26.05";
  };
}

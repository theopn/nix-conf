{

  # packages, variables, and fallthrough NixOS settings
  flake.modules.nixos.nixos-base = { pkgs, ... }:
  {
    programs.firefox.enable = true;
    programs.thunderbird.enable = true;

    # TODO: Keep until Zotero 11 lands
    # See: https://github.com/NixOS/nixpkgs/pull/572466
    nixpkgs.config.permittedInsecurePackages = [
      "firefox-esr-140-bin-unwrapped-140.17.0esr"
    ];

    environment.systemPackages = with pkgs; [
      # paying the price for doing the minimal install
      curl wget gcc gdb git killall
      gnumake zip unzip file jq

      # uhh open source GUI tools
      brave gimp zotero

      # Libreoffice
      libreoffice hunspell hunspellDicts.en_US


      # Propritery
      discord slack spotify zoom-us

      ### -------------------------------- ###
      ### packages that are no longer used ###
      ### -------------------------------- ###

      # CS489 stuff
      #arduino-ide kicad
    ];

    # CS592-FIA stuff
    #services.udev.packages = [ pkgs.python3Packages.chipwhisperer ];

    # Environment variables
    environment.localBinInPath = true;  # add ~/.local/bin to $PATH
    environment.variables = {
      XDG_SCREENSHOTS_DIR = "$HOME/Pictures";
      XDG_PICTURES_DIR = "$HOME/Pictures";
    };

    # Extra zsh functions in /etc/zsh*
    programs.zsh = {
      # I could do this, but I want zsh to be extra stable
      # since this is a login shell.
      # Instead I will add all the features I want in Fish.
      # autosuggestions.enable = true;
      # syntaxHighlighting.enable = true;

      # Since I don't manage zsh with HM, I need to source this file.
      # One small difference is that because I use HM as NixOS module,
      # instead of $HOME/.nix-profile, the file is located at /etc
      # See: https://nix-community.github.io/home-manager/faq/session-variables.html
      shellInit = ''
        [ -r /etc/profiles/per-user/theopn/etc/profile.d/hm-session-vars.sh ] \
        && . /etc/profiles/per-user/theopn/etc/profile.d/hm-session-vars.sh
      '';
    };

  };
}

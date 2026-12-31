{
  flake.modules.nixos.swaylock = { pkgs, ... }: {
    # register swaylock with PAM
    # https://www.reddit.com/r/NixOS/comments/16oiazf/swaylock_fprintd_fingerprint_reader_issues/
    security.pam.services.swaylock = {
      text = ''
        # Try password first
        auth sufficient pam_unix.so try_first_pass likeauth nullok nodelay
        # Then fprintd
        auth sufficient ${pkgs.fprintd}/lib/security/pam_fprintd.so max-tries=1 timeout=5
        #auth sufficient pam_fprintd.so
        # Fallback
        auth include login
      '';
    };
  };

  flake.modules.homeManager.swaylock = { config, pkgs, ... }:
    let
      theo-set-wallpaper = pkgs.writeShellApplication {
        name = "theo-set-wallpaper";
        runtimeInputs = with pkgs; [ imagemagick swaybg dunst ];
        text = builtins.readFile ./scripts/set-wallpaper.sh;
      };
    in
    {
      home.packages = [ theo-set-wallpaper pkgs.swaybg ];
      programs.swaylock = {
        enable = true;
        settings = {
          daemonize = true;
          # allows fingerprint sensor -> RET to unlock
          ignore-empty-password = false;
          show-failed-attempts = true;
          show-keyboard-layout = true;
          scaling = "fill";
          color = "39404F";
          # automatically generated when changing wallpaper with theo-set-wallpaper
          image = "${config.home.homeDirectory}/.local/share/theoshell/sway/lockscreen.png";
        };
      };
    };

  }

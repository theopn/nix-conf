{
  description = "Theo's Nix Flake(s)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim.url = "github:nix-community/nixvim";

    # For the Dendritic pattern
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    # non-flake input
    dotfiles = {
      url = "github:theopn/dotfiles";
      flake = false;
    };
  };

  outputs = inputs@{ self, nixpkgs, nixos-hardware, nix-darwin, home-manager, ... }:
    let
      # scanned modules from import-tree
      dendriticModules = inputs.flake-parts.lib.mkFlake { inherit inputs; } (
        inputs.import-tree ./modules
      );

      # function that populates a common home-manager config
      mkHomeManager = { saymyname, theosHomeManagerModules }: {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.backupFileExtension = "hmbak";
        home-manager.users.${saymyname}.imports = theosHomeManagerModules;
      };
    in
      dendriticModules // {

        darwinConfigurations.beauvoir = nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit inputs; };
          modules = [
            # nix-darwin config & Dendritic modules
            ./hosts/beauvoir/configuration.nix
            {
              imports = with self.modules.darwin; [
                darwin-base
                # modules/mac
                aerospace homebrew
              ];
            }

            # home-manager modules
            home-manager.darwinModules.home-manager
            (mkHomeManager {
              saymyname = "theopn"; # you're goddamn right
              theosHomeManagerModules = with self.modules.homeManager; [
                home-base fonts
                nixvim

                # modules/cli-tools
                bat btop eza fd fzf ripgrep zoxide
                # modules/editor
                neovide vim
                # modules/shell
                fish starship zsh
                # modules/web
                syncthing

                # Packages + config coming from my custom `dot` command (see `modules/dotfiles.nix`)
                dotfiles
                fastfetch git
                kitty { _module.args = { kittyFontName = "ProggyClean Nerd Font"; kittyFontSize = 22; }; }
                lf
              ];
            })
          ];
        };

        nixosConfigurations.wittgenstein = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            nixos-hardware.nixosModules.framework-amd-ai-300-series

            # nixOS config & Dendritic modules
            ./hosts/wittgenstein/configuration.nix
            {
              imports = with self.modules.nixos; [
                nixos-base fonts
                # modules/linux
                fcitx keyring printing udisks2
                # modules/wm
                dconf niri swaylock

                # modules/dev
                podman
                # modules/web
                localsend tailscale
              ];
            }

            # home-manager modules
            home-manager.nixosModules.home-manager
            (mkHomeManager {
              saymyname = "theopn"; # you're goddamn right
              theosHomeManagerModules = with self.modules.homeManager; [
                home-base fonts
                nixvim

                # modules/cli-tools
                bat btop eza fastfetch fd fzf ripgrep zoxide
                # modules/editor
                neovide
                # modules/shell
                fish
                starship zsh
                # modules/web
                syncthing

                # modules/linux
                easyeffects keychain keyring nm-applet portal mate-polkit udiskie xdg-mime
                # modules/wm
                cliphist dconf dunst gammastep
                niri { _module.args = { niriOutput = "eDP-1"; niriScale = 1.67; }; }
                rofi swayidle swaylock theme waybar
                # modules/media
                mpv imv zathura

                # Packages + config coming from my custom `dot` command (see `modules/dotfiles.nix`)
                dotfiles
                fastfetch git
                kitty { _module.args = { kittyFontName = "FantasqueSansM Nerd Font"; kittyFontSize = 16; }; }
                lf tmux vim
              ];
            })

          ];
        };
      };
}


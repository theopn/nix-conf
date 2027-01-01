# Theo's Nix Flake

| ![niri-sc](https://raw.githubusercontent.com/theopn/haunted-tiles/refs/heads/main/assets/niri-sc.png) |
| :--:                                                                                                  |
| NixOS + Niri on `wittgenstein` (my Framework 13)                                                      |

## Hosts

| Host           | Platform       | User(s)  | Notes                                     |
| -------------- | -------------- | -------- | ----------------------------------------- |
| `beauvoir`     | macOS (ARM)    | `theopn` | M4 Mac Mini                               |
| `wittgenstein` | NixOS (x86_64) | `theopn` | Framework Laptop 13 (Ryzen ~AI~ 5 340)    |


## My Update Workflow

Roughly every 2 weeks:

1. Switch to the `flake-update-testing` branch.
2. Run `make update && make` to update `flake.lock` and packages (except the dotfiles hash).
3. Iron out any breaking changes and implement new features.
4. If needed, edit my dotfiles (see [Nix-Dotfiles Hybrid Design](#nix-dotfiles-hybrid-design) below):
    1. Run `make wittgenstein-test-local-dotfiles` to test with the local copy in `~/dotfiles`.
    2. Edit `~/dotfiles`, then commit and push once satisfied.
    3. Run `make update-dotfiles` to pin the new commit.
5. Test the updated packages and configuration for about a week or two.
6. Merge the branch into `main` and tag the merge commit to show that it's stable.
7. Repeat.


## Structure Overview

I use a mix of [the Dendritic Pattern](https://github.com/mightyiam/dendritic) and traditional Flake management.

```
$ tree
.
├── flake.nix
├── hosts
│   ├── beauvoir
│   │   └── configuration.nix
│   └── wittgenstein
│       ├── configuration.nix
│       └── hardware-configuration.nix
└── modules
    ├── base
    │   └── modules...
    ├── from-dotfiles
    │   └── modules...
    ├── mac
    │   └── modules...
    └── shell
        └── more-modules...
```

- `/hosts`: Machine-specific `configuration.nix` and `hardware-configuration.nix` files.
    Typically includes low-level, system-specific configuration.
    Their structures mirror the auto-generated configurations as closely as possible.
- `/modules`: Shared modules across multiple systems, organized by features.
    For example, the `desktop/polkit.nix` module enables Polkit globally in NixOS and configures `mate-polkit` in Home Manager; **everything about Polkit lives in one file**.
    `import-tree` automatically scans subdirectories of `/modules` and makes them available (unless prefixed with `_`).
    Note that subdirectories are purely for organizational purposes; their folder names are not referenced anywhere in the config.

See [my blog post about the partial Dendritic pattern](https://theopark.me/blog/2026-08-19-partial-dendritic-pattern/) for more information.


## Nix-Dotfiles Hybrid Design

My Nix configuration (most of the system settings, services, and Niri config) and my [traditional dotfiles repository](https://github.com/theopn/dotfiles) (shell, Neovim, and other cross-platform dev tools) coexist.

Instead of using Stow like I do on other platforms, `./modules/dotfiles.nix` provides a `dot` function that offers both the reproducibility of Nix and the flexibility of regular dotfiles.

- If `is_using_local_dotfiles` is `true`, Nix links to the local copy in `~/dotfiles`, so I can edit the dotfiles and see the changes as I make them.
    This mode is only reachable through `make $(hostname)-local-dotfiles` (requires `--impure` flag), which creates a temporary (`nixos-rebuild test`) generation.
- If `is_using_local_dotfiles` is `false`, Nix links to the pinned version in the Nix store, as specified by `flake.lock`.
    I cannot edit the dotfiles in this mode (the symlinks point into the read-only store, and `~/dotfiles` is ignored).

To make things easier, `is_using_local_dotfiles` follows the environment variable `LOCAL_DOTFILES=1`, which `make $(hostname)-test-local-dotfiles` sets automatically.
The other `make $(hostname)` variations do not set it, so they build from the pinned, uneditable dotfiles.

This lets me tinker with the dotfiles in local mode, push the changes once I am satisfied, and update `flake.lock` to pin them.

See [my blog post](TODO) for more details behind this design decision.


## Adding a New Host

### Installing Nix(OS)

- **NixOS:** Read my [NixOS Minimal Installation with LUKS Encryption Guide](./nixos-minimal-install-w-luks.md).
- **nix-darwin:**
    ```sh
    # Install Determinate Nix
    curl -fsSL https://install.determinate.systems/nix | sh -s -- install

    # Clone configuration and bootstrap
    cd && git clone git@github.com:theopn/nix-conf.git
    cd ~/nix-conf
    nix run nix-darwin -- switch --flake .#beauvoir
    ```

### Adding a New Flake Output

1. Create a new directory in `/hosts` and copy over `configuration.nix` and `hardware-configuration.nix`.
    Keep the hardware config as stock as possible; `configuration.nix` should require minimal modification (reference existing host configurations as needed).
2. Define the new host output in `flake.nix`. For example, to add a new NixOS configuration:
    ```nix
    nixosConfigurations.theosNewFancyLaptop = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
            # Find your hardware module at: https://github.com/NixOS/nixos-hardware
            nixos-hardware.nixosModules.the-laptop

            # NixOS config
            ./hosts/theosNewFancyLaptop/configuration.nix

            # Dendritic modules for NixOS
            {
                imports = with self.modules.nixos; [
                nixos-base fonts
                other nixos related modules
                ];
            }

            # Dendritic modules for HM
            home-manager.nixosModules.home-manager
            (mkHomeManager {
                saymyname = "theopn"; # you're goddamn right
                theosHomeManagerModules = with self.modules.homeManager; [
                home-base fonts dotfiles

                other home manager modules for this system
                ];
              })
        ];
    };
    ```
3. Run `make`!


### Post-installation

Since I do not use a display manager, you will be dropped into a TTY (with a beautiful Terminus font) upon boot.

1. Use the `keychain_load` alias in Zsh to manually load SSH keys.
    I intentionally disabled Zsh integration to prevent blocking the login shell.
    Manual loading ensures the SSH agent is inherited by all child processes.
2. Use `niri-session` to launch Niri alongside necessary `systemd` services (swayidle, Waybar, etc., managed via the `niri.session` target).
3. Set the wallpaper and generate a cached lockscreen image using:
    ```sh
    theo-set-wallpaper /path/to/any/image/accepted/by/imagemagick
    ```

The following files are not reproduced by Nix:

- Private SSH keys in `~/.ssh`
- My personal files in `~/nas` (mirrored to my NAS via Syncthing)
- Cloned repositories in `~/cloned` (hosted on GitHub, mirrored to GitLab)

Any other files on my system simply do not exist to me (at least mentally).

> *Fugayzi, fugazi. It's a whazy. It's a woozy. It's fairy dust.*
> ...
> *It's not f\*\*\*ing real!*

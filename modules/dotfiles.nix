{ inputs, ... }:
{
  # Basically `stow --no-folding` but in Nix.
  # `home.file = dot "kitty"` sources my Kitty config in Dotfiles
  # and creates symlinks for individual files.
  # `is_using_local_version` deteremines whether to use the version in `flake.lock` or ~/dotfiles
  # Workflow:
  # 1. Set the variable to true and rebuild
  # 2. Make changes in Dotfiles repo, commit, and test it out
  # 3. `nix flake update dotfiles` to update the Dotfiles hash to the new stable version
  flake.modules.homeManager.dotfiles = { config, lib, ... }:
  let
    # Set to `true` to use ~/dotfiles instead for testing
      is_using_local_version = false;
      # is_using_local_version = true;
    local_version = "${config.home.homeDirectory}/dotfiles";
  in {
    _module.args.dot = pkg:
      let root = "${inputs.dotfiles}/${pkg}";
      # 2. turn pairs into attribute set
      in lib.listToAttrs (
        # 1. turn each file into name/value pair
        map (file:

        # turn into relative path, like `.config/kitty/kitty.conf`
        let rel = builtins.unsafeDiscardStringContext
                    (lib.removePrefix "${root}/" (toString file));

        in lib.nameValuePair rel {
          source =
            if is_using_local_version
            then config.lib.file.mkOutOfStoreSymlink "${local_version}/${pkg}/${rel}"
            else file;
        }) (lib.filesystem.listFilesRecursive root));
  };
}

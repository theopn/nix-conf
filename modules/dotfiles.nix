{ inputs, ... }:
{
  # Basically `stow --no-folding` but in Nix.
  # `home.file = dot "kitty"` sources my Kitty config in Dotfiles
  # and creates symlinks for individual files.
  # `is_using_local_version` deteremines whether to use the version in `flake.lock` or ~/dotfiles
  # Workflow:
  # 1. Supply LOCAL_DOTFILES=1 and rebuild using --impure flag (use `make wittgenstein-local-dotfiles`)
  #    `make wittgenstein` (full rebuild switch) should be rerjected since it lacks --impure flag
  # 2. Make changes in Dotfiles repo, commit, and test the system
  # 3. `nix flake update dotfiles` to update the Dotfiles hash when everything is deemed stable
  flake.modules.homeManager.dotfiles = { config, lib, ... }:
  let
    # If set true (LOCAL_DOTFILES=1), use ~/dotfiles instead of pinned version
    is_using_local_dotfiles = builtins.getEnv "LOCAL_DOTFILES" == "1";
    local_dotfiles = "${config.home.homeDirectory}/dotfiles";
  in {
    _module.args.dot = pkg:
      let

        # set the list based on the version of dotfiles we are using.
        # This handles the case where local dotfiles created/deleted files
        # Buidling this requires --impure flag
        base = if is_using_local_dotfiles then local_dotfiles else "${inputs.dotfiles}";
        root = "${base}/${pkg}";

      # 2. turn pairs into attribute set
      in lib.listToAttrs (
        # 1. turn each file into name/value pair
        map (file:

        # turn into relative path, like `.config/kitty/kitty.conf`
        let rel = builtins.unsafeDiscardStringContext
                    (lib.removePrefix "${root}/" (toString file));

        in lib.nameValuePair rel {
          source =
            if is_using_local_dotfiles
            then config.lib.file.mkOutOfStoreSymlink "${local_dotfiles}/${pkg}/${rel}"
            else file;
        }) (lib.filesystem.listFilesRecursive root));
  };
}

{
  flake.modules.homeManager.kitty = { pkgs, lib, dot, kittyFontName, kittyFontSize, ... }: {
    home.packages = [ pkgs.kitty ];

    # kitty.conf, current-theme.conf (Nordfox), tab_bar.py, macos-launch-services-cmdline
    home.file = dot "kitty";

    # my kitty.conf in dotfiles is built for macOS, but some settings are OS-specific
    # My workaround is to optionally include `local.conf` in the end (in which doesn't exist in my mac)
    # and generate one in Linux to override some settings
    xdg.configFile."kitty/local.conf".text = ''
      font_family ${kittyFontName}
      font_size ${toString kittyFontSize}

      '' + lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''

      # behavior is up to compositor, but Niri needs decoration to support transparency
      hide_window_decorations no

      # my dotfiles config sources /opt/homebrew/fish so I only need this in NixOS
      shell ${lib.getExe pkgs.fish} --login --interactive
    '';

  };
}

# Before adopting the hybrid module design, I had something like:
# {
#   flake.modules.homeManager.kitty = { pkgs, kittyFontName, kittyFontSize, ... }: {
#     xdg.configFile."kitty/tab_bar.py".source = ./kitty/tab_bar.py;
#
#     programs.kitty = {
#
#       enable = true;
#
#       # https://sw.kovidgoyal.net/kitty/faq/#how-do-i-specify-command-line-options-for-kitty-on-macos
#       darwinLaunchOptions = [
#         "--single-instance"
#       ];
#
#       themeFile = "Nordfox";
#
#       font = { name = kittyFontName; size = kittyFontSize; };
#
#       settings = {
#         bold_font = "auto";
#         ...
#         hide_window_decorations = if pkgs.stdenv.hostPlatform.isDarwin then "titlebar-only" else "no";
#
#         ...
#         shell = "${pkgs.fish}/bin/fish --login --interactive";
#       };
#
#       extraConfig = ''
#         scrollback_pager nvim -u NONE
#           \ -c "set noswapfile"
#           \ -c "set noautoread"
#           \ -c "set scrollback=10000"
#           \ -c "write! ~/.local/state/kitty-scrollback-buffer | term cat ~/.local/state/kitty-scrollback-buffer; sleep 100"
#           \ -c "set clipboard+=unnamedplus"
#           \ -c "xnoremap <SPACE>y \"+y"
#           \ -c "tnoremap <ESC> <C-\\><C-n>"
#           \ -c "nnoremap i <NOP>"
#           \ -c "nnoremap q :qa!<CR>"
#           \ -c "normal +G"
#           \ -
#       '';
#
#       # 4. Keyboard Shortcuts
#       keybindings = {
#         "ctrl+a>ctrl+a" = "send_text all \\x01";
#
#         ...
#       };
#     };
#
#   };  # flake module ends
# }

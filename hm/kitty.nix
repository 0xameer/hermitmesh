{ config, nixgl, pkgs, lib, ... }: {
  home.sessionVariables = rec {
    TERMINAL = "xterm-kitty";
    TERMINFO_DIRS = "${pkgs.kitty.terminfo.outPath}/share/terminfo";
    SHELL = "zsh";
    EDITOR = "${pkgs.emacs-nox}/bin/emacsclient -nw -a \\ \\";
    GIT_EDITOR = EDITOR;
    VISUAL = "${pkgs.emacs-nox}/bin/emacs-30.1 -cna \\ \\";
  };

  programs.kitty = {
    enable = true;
    package = config.lib.nixGL.wrap pkgs.kitty;
    shellIntegration.enableZshIntegration = true;
    theme = "Gruvbox Material Dark Hard";
    settings = {
      enable_audio_bell = false;
      hide_window_decorations = false;
      #confirm_os_window_close = 0;
      background_opacity = "0.92";
      font_size = "12.0";
      font_family = "BerkeleyMono Nerd Font";
      bold_font = "auto";
      italic_font = "auto";
      bold_italic_font = "auto";
    };
    keybindings = {
      "ctrl+plus" = "change_font_size all +2.0";
      "ctrl+minus" = "change_font_size all -2.0";
    };

  };
}

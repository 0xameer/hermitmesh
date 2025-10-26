{ config, pkgs, ... }: {

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    tmux.enableShellIntegration = true;
    tmux.shellIntegrationOptions = [ "-d 40%" ];
    #changeDirWidgetOptions = [ "--preview 'tree -C {} | head -200'" ];

    defaultCommand = "fd -tf -c always -H --ignore-file ${./ignore} -E .git";
    #defaultOptions = words "--ansi --reverse --multi --filepath-word";
    fileWidgetCommand = "rg --files";
    fileWidgetOptions = [
      "--preview 'bat -n --color=always {}'"
      "--bind 'ctrl-/:change-preview-window(down|hidden|)'"
    ];

  };
}

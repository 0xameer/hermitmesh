{
  #possibly refines ls path, issue with dired
  #ls = "ls --color=auto -F";
  ta = "tmux attach -t";
  tad = "tmux attach -d -t";
  ytd =
    "yt-dlp --sponsorblock-mark all --merge-output-format mp4 --write-subs --embed-subs --sub-langs en";
  tsd = "_tmux_directory_session";
  tkss = "tmux kill-session -t";
  tskv = "tmux kill-server";
  tl = "tmux list-sessions";
  tmux = "_zsh_tmux_plugin_run";
  tmuxconf = "$EDITOR $ZSH_TMUX_CONFIG";
  ts = "tmux new-session -s";

}

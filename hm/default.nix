{ config, lib, pkgs, ... }: {
  imports = [
    #./podman-proxy.nix
    ./firefox.nix
    ./emacs.nix
    ./git.nix
    ./htop.nix
    ./yt-dlp.nix
    #./syncthing.nix
    ./tmux.nix
    ./zsh.nix
    ./fonts.nix
    ./neovim
    ./eza.nix
    ./fzf.nix
    ./kitty.nix
    ./sops.nix
    ./bottom.nix
    #./neovim
    #./mpv.nix
    #./postgresql.nix
    #./podman-workaround.nix
  ];
}

{ config, lib, pkgs, ... }: {
  imports = [
    #./podman-proxy.nix
    ./firefox.nix
    ./emacs.nix
    ./git.nix
    ./tmux.nix
    ./zsh.nix
    ./eza.nix
    ./fzf.nix
    ./kitty.nix
    #./postgresql.nix
    #./podman-workaround.nix
  ];
}

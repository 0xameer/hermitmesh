{ config, lib, pkgs, ... }: {
  imports = [
    #./podman-proxy.nix
    ./firefox.nix
    ./emacs.nix
    ./git.nix
    ./htop.nix
    #./syncthing.nix
    ./tmux.nix
    ./zsh.nix
    ./fonts.nix
    ./eza.nix
    ./fzf.nix
    ./kitty.nix
    ./sops.nix
    ./bottom.nix
    #./mpv.nix
    #./postgresql.nix
    #./podman-workaround.nix
  ];
}

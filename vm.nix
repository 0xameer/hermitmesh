{ config, pkgs, ... }:

{

  users.motd = "nm";

  networking.hostName = "";
  system.stateVersion = "23.05";

  virtualisation.containerd = {
    enable = true;
    settings = { snapshotter = "zfs"; };
  };
  # I am doing it for tailscale
  # kernel modules and settings required by Kubernetes
  fileSystems."/var/lib/containerd" = {
    device = "/dev/zvol/rpool/containerd";
    fsType = "ext4";
  };

  boot.kernelModules = [ "overlay" "br_netfilter" ];
  boot.kernel.sysctl = {
    "net.bridge.bridge-nf-call-iptables" = 1;
    "net.bridge.bridge-nf-call-ip6tables" = 1;
    "net.ipv4.ip_forward" = 1;
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    wget
    ripgrep
    prometheus-node-exporter
    prometheus-process-exporter
    kubernetes
    containerd
    cri-tools

    ebtables
    ethtool
    socat
    iptables
    conntrack-tools
    (import ./hostname.nix)
  ];

  systemd.services.hostname-init = {
    enable = true;
    description = "set the hostname to the IP";
    serviceConfig = { ExecStart = "/run/current-system/sw/bin/hostname-init"; };
    wantedBy = [ "network-online.target" ];
    after = [ "network-online.target" ];
  };
  interactive.nodes.machine = {
    services.openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "yes";
        PermitEmptyPasswords = "yes";
      };
    };
    security.pam.services.sshd.allowNullPassword = true;
    virtualisation.forwardPorts = [{
      from = "host";
      host.port = 2222;
      guest.port = 22;
    }];
  };
  # nix build .#default.driverInteractive

  environment.variables.EDITOR = "nano";

  # Enable the OpenSSH daemon.
  users.users.root.initialPassword = "root";
  services.openssh.enable = true;
  services.openssh.passwordAuthentication = true;
  services.openssh.permitRootLogin = "yes";
  networking.firewall.enable = false;

}

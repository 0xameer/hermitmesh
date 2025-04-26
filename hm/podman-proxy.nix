# PODMAN WORKAROUND
# for pasta
{ config, pkgs, ... }:

{

  systemd.user.services.podmanworkaround = {
    enable = true;
    description = "User-level proxy to system-level multi-user.target";
    documentation = [
      "https://github.com/containers/podman/issues/22197"
      "man:podman-systemd.unit(5)"
    ];
    wantedBy = [ "default.target" ];
    after = [ "network.target" ];
    path = [ "/run/wrappers" ];
    serviceConfig = {
      Type = "oneshot";
      # Set a timeout as by default oneshot does not have one and in case network-online.target
      # never comes online we do not want to block forever, 90s is the default systemd unit timeout.
      TimeoutStartSec = 90;
      ExecStart =
        "${pkgs.bash}/bin/bash -c 'until systemctl is-active multi-user.target; do echo wait for multi-user.target; sleep 0.5; done; echo multi-user.target is active'";
      RemainAfterExit = "yes";
    };
  };

  systemd.user.targets.podmanworkaround = {
    enable = true;
    description = "User-level multi-user.target";
    documentation = [
      "https://github.com/containers/podman/issues/22197"
      "man:podman-systemd.unit(5)"
    ];
    requires = [ "podmanworkaround.service" ];
    wants = [ "podmanworkaround.service" ];
    after = [ "podmanworkaround.service" ];
  };

}

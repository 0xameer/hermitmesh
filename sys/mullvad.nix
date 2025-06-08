# nspwan container

# skim this blog post:
# https://blog.beardhatcode.be/2020/12/Declarative-Nixos-Containers.html
{}: {
  networking.nat.enable = true;
  networking.nat.internalInterfaces = [ "ve-mullvad-vpn" ];

  # change this to your actual network interface (run ifconfig or ip a)
  networking.nat.externalInterface = "eth0";

  # critical fix for mullvad-daemon to run in container, otherwise errors with: "EPERM: Operation not permitted"
  # It seems net_cls API filesystem is deprecated as it's part of cgroup v1. So it's not available by default on hosts using cgroup v2.
  # https://github.com/mullvad/mullvadvpn-app/issues/5408#issuecomment-1805189128
  fileSystems."/tmp/net_cls" = {
    device = "net_cls";
    fsType = "cgroup";
    options = [ "net_cls" ];
  };

  containers.mullvad-vpn = {
    ephemeral = true;
    autoStart = true;
    privateNetwork = true;

    # these IP choices are arbitrary, copied from https://blog.beardhatcode.be/2020/12/Declarative-Nixos-Containers.html
    hostAddress = "192.168.100.2";
    localAddress = "192.168.100.11";

    bindMounts = {
      "/etc/mullvad-vpn" = {
        hostPath = "/persist/etc/mullvad-vpn";
        isReadOnly = false;
      };
      "/var/cache/mullvad-vpn" = {
        hostPath = "/persist/var/cache/mullvad-vpn";
        isReadOnly = false;
      };
      "/var/log/mullvad-vpn" = {
        hostPath = "/persist/var/log/mullvad-vpn";
        isReadOnly = false;
      };
    };

    config = { pkgs, ... }: {
      # apparently need this for DNS to work
      networking.useHostResolvConf = false;
      services.resolved.enable = true;

      services.openssh.enable = true;
      users.users.root.openssh.authorizedKeys.keys = [
        # replace with your actual public key
        "ssh-ed25519 ...."
      ];

      services.mullvad-vpn.enable = true;
      # each mullvad account login will generate a new "device" (wireguard key)
      # and you're limited to 5 devices per account
      # go to https://mullvad.net/en/account/devices to clear out old devices
      systemd.services."mullvad-daemon".postStart = ''
        while ! ${pkgs.mullvad}/bin/mullvad status >/dev/null; do sleep 1; done

        # REPLACE with your actual mullvad account number
        account="1111111111111111"

        # only login if we're not already logged in otherwise we'll get a new device
        current_account="$(${pkgs.mullvad}/bin/mullvad account get | grep "account:" | sed 's/.* //')"
        if [[ "$current_account" != "$account" ]]; then
          ${pkgs.mullvad}/bin/mullvad account login "$account"
        fi

        ${pkgs.mullvad}/bin/mullvad lan set allow
        ${pkgs.mullvad}/bin/mullvad relay set location us sjc
        ${pkgs.mullvad}/bin/mullvad lockdown-mode set on
        ${pkgs.mullvad}/bin/mullvad auto-connect set on

        # disconnect/reconnect is dirty hack to fix mullvad-daemon not reconnecting after a suspend
        ${pkgs.mullvad}/bin/mullvad disconnect
        sleep 0.1
        ${pkgs.mullvad}/bin/mullvad connect
      '';

      # create a socks proxy on host port 1337
      services.autossh.sessions = [{
        name = "mullvad-socks-proxy";
        user = "ubuntu";
        extraArguments =
          "-o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -D 1337 -nNT root@192.168.100.11";
      }];

      # hack to wait for mullvad-daemon to be ready before starting autossh
      systemd.services.autossh-mullvad-socks-proxy = {
        serviceConfig.ExecStartPre = lib.mkBefore [
          "+${pkgs.bash}/bin/bash -c 'until ${pkgs.openssh}/bin/ssh -i /home/ubuntu/.ssh/id_ed25519 -o ConnectTimeout=10 -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no root@192.168.100.11 ping -c1 google.com; do ${pkgs.coreutils}/bin/sleep 1; done'"
        ];
      };

    };

  };
}

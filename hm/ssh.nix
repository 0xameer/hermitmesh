# new module compare and fix
# Host nixhop
#         HostName 127.0.0.1
#         Port 2022
#         User ec2-user

# Host nixdev
#         HostName <private ip>
#         ProxyJump nixhop
#         Compression yes
# { lib, config, pkgs, ... }:
# # 192.168.1.* is private and not routable on public inrenet , only loopback this can be router's default ip addr.
# # To hijack newly created SSH sessions we can leverage a feature known as SSH multiplexing. This feature allows for the creation of control sockets that enable an attacker to create their own sessions inside the original user' socket, without re-authentication. The ControlMaster feature was introduced in OpenSSH 4,
# let
#   lib = pkgs.stdenv.lib;
#   workUser = "git-user";
#   workHosts = [ "*.mkfq.pp.ua" "192.168.1.*" ];
#   gpgRemoteForward = {
#     bind.address = "/run/user/1000/gnupg/S.gpg-agent";
#     host.address = "/run/user/1000/gnupg/S.gpg-agent.extra";
#   };
#   gpgSSHRemoteForward = {
#     bind.address = "/run/user/1000/gnupg/S.gpg-agent.ssh";
#     host.address = "/run/user/1000/gnupg/S.gpg-agent.ssh";
#   };

#   inherit (lib) optionalAttrs importTOML hasAttr attrsets mkIf;
#   metadata = importTOML ./hosts.toml;

#   hasWireguard = name: value: hasAttr "wireguard" value;
#   hasAddrs = name: value: hasAttr "addrs" value;
#   hasSShAndRemoteForward = v:
#     (hasAttr "ssh" v) && (hasAttr "gpgRemoteForward" v.ssh);
#   hasCommand = v: hasAttr "command" v;

#   hostWireguardIP = v: "${v.wireguard.addrs.v4}";
#   hostIP = v: "${v.addrs.v4}";
#   hostRemoteCommand = v: "${v.command}";

#   hostToSSHConfigItem = value: ipfn: {
#     hostname = ipfn value;
#     remoteForwards = mkIf (hasSShAndRemoteForward value) [
#       gpgRemoteForward
#       gpgSSHRemoteForward
#     ];
#     # FIXME: need support for RemoteCommand in home-manager
#     # RemoteCommand = mkIf (hasCommand value) hostRemoteCommand value;
#   };
#   hostToSSHConfig = suffix: ipfn: name: value:
#     attrsets.nameValuePair (toString "${name}${suffix}")
#       (hostToSSHConfigItem value ipfn);

#   vpnConfig = attrsets.mapAttrs' (hostToSSHConfig ".vpn" hostWireguardIP)
#     (attrsets.filterAttrs hasWireguard metadata.hosts);
#   homeConfig = attrsets.mapAttrs' (hostToSSHConfig ".home" hostIP)
#     (attrsets.filterAttrs hasAddrs metadata.hosts);
# in
# {
#   home.file.".ssh/sockets/.placeholder".text = "";
#   programs.ssh = {
#     enable = true;
#     serverAliveInterval = 60;
#     hashKnownHosts = true;
#     userKnownHostsFile = "${config.xdg.configHome}/ssh/known_hosts";
#     controlMaster = "auto";
#     controlPersist = "10m";
#     #   # hostKeys = [
#     #   #           "${../../secrets/machines + "/${config.networking.hostName}/initrd/ssh_host_ed25519_key"}"
#     #   #         ];
#     controlPath = "${config.home.homeDirectory}/.ssh/sockets/%u-%l-%r@%h:%p";
#     matchBlocks = {
#       "github.com" = {
#         hostname = "github.com";
#         identityFile = "~/.ssh/id_rsa";
#         identitiesOnly = true;
#         user = "git";
#         extraOptions = {
#           controlMaster = "auto";
#           controlPersist = "360";
#         };
#       };
#       "gitlab.com" = {
#         hostname = "gitlab.com";
#         user = "git";
#         identityFile = "~/.ssh/id_rsa";
#         identitiesOnly = true;
#         extraOptions = {
#           controlMaster = "auto";
#           controlPersist = "360";
#         };
#       };
#       "git.sr.ht" = {
#         hostname = "git.sr.ht";
#         identityFile = "~/.ssh/id_rsa";
#         identitiesOnly = true;
#         user = "git";
#         extraOptions = {
#           controlMaster = "auto";
#           controlPersist = "360";
#         };
#       };
#       "git.disroot.org" = {
#         hostname = "git.disroot.org";
#         identityFile = "~/.ssh/id_ed25519";
#         identitiesOnly = true;
#         user = "git";
#         extraOptions = {
#           controlMaster = "auto";
#           controlPersist = "360";
#         };
#       };
#       "*.redhat.com" = { user = "carnotweat"; };
#       "bootstrap.ospqa.com" = { forwardAgent = true; };
#       "192.168.1.*" = {
#         forwardAgent = true;
#         extraOptions = {
#           StrictHostKeyChecking = "no";
#           UserKnownHostsFile = "/dev/null";
#         };
#       };
#       "10.100.0.*" = { forwardAgent = true; };
#     } // homeConfig // vpnConfig;

#   };
#   # programs.ssh = {
#   #   enable = true;
#   #   logLevel = "INFO";
#   #   #they can be different for each mathcblock
#   #   # forwardAgent = false;
#   #   # hashKnownHosts = true;
#   #   # compression = true;
#   #   # controlPersist = "10m";
#   #   # controlMaster = "auto";
#   #   hashKnownHosts = true;
#   #   userKnownHostsFile = "${HOME}/.ssh/known_hosts";
#   #   serverAliveInterval = 15;
#   #   extraConfig = ''
#   #     VerifyHostKeyDNS ask
#   #     CanonicalizeHostname yes
#   #     CanonicalizeFallbackLocal no
#   #     CanonicalizeMaxDots 0
#   #     CanonicalDomains home.arpa *.mkfq.pp.ua
#   #     IdentitiesOnly yes
#   #   '';
#   #   includes = [ "local.ssh_config" ];
#   #   # for multiplexing
#   #   controlPath = "~/.ssh/sockets/%r@%h-%p";
#   #   #controlPath = "~/.ssh/master-%r@%h:%p";
#   #   # TODO

#   #   matchBlocks = {
#   #     "github.com" = {
#   #       hostname = "github.com";
#   #       identityFile = "~/.ssh/id_rsa";
#   #       identitiesOnly = true;
#   #     };

#   #     "git.sr.ht" = {
#   #       hostname = "git.sr.ht";
#   #       identityFile = "~/.ssh/id_rsa";
#   #       identitiesOnly = true;
#   #     };
#   #     "git.disroot.org" = {
#   #       hostname = "git.disroot.org";
#   #       identityFile = "~/.ssh/id_rsa";
#   #       identitiesOnly = true;
#   #     };

#   #     # needs an extrernal server like hetzener
#   #     # for ci/cd
#   #     "rsyncd" = {
#   #       user = "www-data";
#   #       hostname = "rsync-remote";
#   #       # for custom port
#   #       #port = 1234
#   #       identityFile = "${HOME}/.ssh/id_ed25519";
#   #       IdentitiesOnly = yes;
#   #     };
#   #     "sync-server" = {
#   #       hostname = "host.foo.tld";
#   #       user = "root";
#   #       port = 22;
#   #       identityFile = "~/.ssh/id_ecdsa";
#   #     };
#   #     "bastion-proxy" = {
#   #       hostname = "bastion.mkfq.pp.ua";
#   #       user = "pubnix";
#   #       port = 443;
#   #       identityFile = "~/.ssh/id_rsa";
#   #       identitiesOnly = true;
#   #       dynamicForwards = [{ port = 8080; }];
#   #       extraOptions = { RequestTTY = "no"; };
#   #     };
#   #     work = {
#   #       host = (lib.concatStringsSep " " workHosts);
#   #       user = workUser;
#   #       proxyJump = "bastion-proxy";
#   #       certificateFile = "~/.ssh/id_ecdsa-cert.pub";
#   #       identitiesOnly = true;
#   #     };
#   #   };
#   # };

# }
# use it
# programs.ssh.knownHosts = lib.filterAttrs (n: v: v != null) (lib.concatMapAttrs
#   (host: cfg: {
#     ${host} = {
#       hostNames = cfg.hostNames;
#       publicKey = cfg.hostKey;
#     };
#     "${host}-remote-unlock" =
#       if cfg.remoteUnlock != null then {
#         hostNames = builtins.filter (h: h != null) [ cfg.remoteUnlock.clearnetHost cfg.remoteUnlock.onionHost ];
#         publicKey = cfg.remoteUnlock.hostKey;
#       } else null;
#   })
#   config.machines.hosts);

# # prebuilt cmds for easy ssh LUKS unlock
# environment.shellAliases =
#   let

# # TODO: Old ssh keys I will remove some day...
# machines.ssh.userKeys = [
#   "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMVR/R3ZOsv7TZbICGBCHdjh1NDT8SnswUyINeJOC7QG"
#   "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE0dcqL/FhHmv+a1iz3f9LJ48xubO7MZHy35rW9SZOYM"
#   "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHSkKiRUUmnErOKGx81nyge/9KqjkPh8BfDk0D3oP586" # nat
# ];

# old module
{ lib, config, pkgs, ... }:

let
  lib = pkgs.stdenv.lib;
  workUser = "git-user";
  workHosts = [ "*.mkfq.pp.ua" "192.168.1.*" ];

in {

  programs.ssh = {
    enable = true;
    # fwd agent when connecting to trusted servers
    forwardAgent = false;
    hashKnownHosts = true;
    controlMaster = "auto";
    # multiplexing socket/server path
    controlPath = "~/.ssh/master-%r@%h:%p";
    # ProxyCommand ${pkgs.socat}/bin/socat - OPENSSL:bastion.mkfq.pp.ua:443
    extraConfig = ''
      GlobalKnownHostsFile ~/.config/ssh/ssh_known_hosts
      StrictHostKeyChecking yes
      Host bastion.mkfq.pp.ua
          ProxyCommand ssh -W %h:%p mkfq.pp.ua
      StreamLocalBindUnlink yes
      IdentityFile ~/.ssh/id_ed25519
      IdentityFile ~/.ssh/id_rsa
    '';
    # nix-on-droid uses `nix-on-droid` as username
    matchBlocks = {
      "phone" = {
        hostname = "host.foo.tld";
        user = "nix-on-droid";
        port = 22;
        identityFile = "~/.ssh/id_ecdsa";
      };
      "github.com" = {
        user = "git";
        hostname = "github.com";
        port = 443;
        identityFile = "~/.ssh/id_rsa";
        identitiesOnly = true;
      };
      # also for forgego runners, to deploy
      "git.disroot.org" = {
        user = "git";
        hostname = "git.disroot.org";
        #port = 443;
        identityFile = "~/.ssh/id_ed25519";
        identitiesOnly = true;
      };
      "bastion-proxy" = {
        hostname = "bastion.example.net";
        user = "github-user";
        port = 443;
        identityFile = "~/.ssh/id_rsa";
        identitiesOnly = true;
        dynamicForwards = [{ port = 8080; }];
        extraOptions = { RequestTTY = "no"; };
      };
      work = {
        host = (lib.concatStringsSep " " workHosts);
        user = workUser;
        proxyJump = "bastion-proxy";
        certificateFile = "~/.ssh/id_ecdsa-cert.pub";
        identitiesOnly = true;
      };
    };
  };
}

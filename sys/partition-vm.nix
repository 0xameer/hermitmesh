{ lib, config, ... }:

{
  # No need for modulesPath/qemu-vm.nix
  # rootDisk is now defined in modules/vm/rootdisk.nix
  #  options.disko.devices = lib.mkOption {
  #   type = with lib.types; submodule { ... };
  # }

  # means:

  #     Every attribute under disko.devices (disk, lvm_vg, etc.) will itself have its own nested options and config.

  #     This allows composition, inheritance, and merging behavior \u2014 not just static attrsets.

  # That\u2019s why :t outputs...config.disko.devices looks like \u201ca set\u201d,
  # but internally, its actually a lazy-merged tree of submodules.

  imports = [ ./vm-disk.nix ];
  disko.devices = {
    nodev = {
      "/tmp" = {
        fsType = "tmpfs";
        mountOptions = [ "mode=1777" "size=2G" ];
      };
    };
    disk.${lib.removePrefix "/dev/" config.disko.rootDisk} = {
      type = "disk";
      device = config.disko.rootDisk;
      imageSize = "40G"; # optional, for VMs only
      content = {
        type = "gpt";
        partitions = {
          boot = {
            size = "512M";
            type = "ef00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          # fixme find out who is injecting swap partion uuid
          # encryptedSwap = {
          #   size = "10M";
          #   content = {
          #     type = "swap";
          #     randomEncryption = true;
          #     priority =
          #       100; # prefer to encrypt as long as we have space for it
          #   };
          # };
          # plainSwap = {
          #   size = "2G";
          #   content = {
          #     type = "swap";
          #     discardPolicy = "both";
          #     resumeDevice = true; # resume from hiberation from this device
          #   };
          # };

          root = {
            size = "100%";
            type = "8300";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
          nix = {
            size = "8G";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/nix";
              mountOptions = [ "noatime" ];
            };
          };
          home = {
            size = "10G";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/home";
              mountOptions = [ "defaults" ];
            };
          };
        };
      };
    };
  };
  # Volatile in-RAM tmpfs
  # not a parition , just amount entry

  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";

}

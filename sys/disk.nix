{ lib, config, system, ... }: {
  # Enable LUKS and declare the encrypted root device by UUID
  boot.initrd.luks.enable = true;
  boot.initrd.luks.forceLuksSupportInInitrd = true;
  # this is world readable
  # boot.initrd.secrets = {
  #          "/etc/secret" = /path/to/secret;
  #        };
  # Replace with your actual encrypted root partition UUID
  boot.initrd.luks.devices = {
    cryptroot = {
      device = "/dev/disk/by-uuid/54e35868-15c6-407a-a14d-cf7b46b8f48b";
      name = "cryptroot";
      preLVM = true; # set true if you use LVM inside LUKS, else omit
    };
  };

  # Enable networking for initrd to allow SSH remote unlocking
  boot.initrd.network.enable = true;

  # Kernel modules needed to bring up network devices in initrd
  boot.initrd.kernelModules = [ "virtio_net" "e1000" ];

  # Sometimes waiting a moment for network hardware to initialize helps
  boot.initrd.preLVMCommands = ''
    sleep 1
  '';

  # Setup the SSH server inside initrd for remote unlocking
  boot.initrd.network.ssh = {
    enable = true;
    port = 222; # You can customize the port
    hostKeys = [
      "/etc/ssh/initrd_ssh_host_ed25519_key"
      # Make sure initrd has the SSH host keys
    ];
    authorizedKeys = [
      "ssh-ed25519 AAAA...yourPublicKey..." # Usually reuse your user's keys or specify here
    ];
  };

  # This profile script prompts to unlock the encrypted disk via SSH session
  boot.initrd.network.postCommands =
    let disk = "/dev/disk/by-uuid/54e35868-15c6-407a-a14d-cf7b46b8f48b";
    in ''
      echo 'cryptsetup open ${disk} cryptroot --type luks && echo > /tmp/continue' >> /root/.profile
      echo 'Starting sshd...'
    '';

  # The initrd will wait for /tmp/continue to be written before boot proceeds
  boot.initrd.postDeviceCommands = ''
    echo 'Waiting for root device to be opened...'
    mkfifo /tmp/continue
    cat /tmp/continue
  '';

  # Bootloader config, for example systemd-boot:
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Optionally, expose SSH authorized keys to root for unlock
  users.users.root.openssh.authorizedKeys.keys =
    [ "ssh-ed25519 AAAA...yourPublicKey..." ];

  # networking config
  networking.useDHCP = lib.mkDefault true;
}

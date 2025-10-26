{
  virtualisation.qemu.package = pkgs.qemu_9_2;

  networking.firewall = {
    enable = true;
    nftables.enable = true;
    nftables.rules = ''
      flush ruleset

      table ip nat {
        chain postrouting {
          type nat hook postrouting priority 100;
          oifname "enp3s0" masquerade;  # Host main network interface
        }
      }

      chain input {
        type filter hook input priority 0; policy drop;
        ct state established,related accept;
        iif "lo" accept;

        # Allow SSH, git on host
        tcp dport { 22, 9418 } accept;

        # Allow Tailscale on host
        udp dport { 41641 } accept;
      }

      chain forward {
        type filter hook forward priority 0; policy drop;
        iifname "vmnet0" accept;
        oifname "vmnet0" accept;
        ct state established,related accept;
      }
    '';
  };

  networking.forwardPorts = true;
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1; # Enable routing
  };

  networking.interfaces.vmnet0 = {
    ipv4.addresses = [{
      address = "10.100.100.1";
      prefixLength = 24;
    }];
  };

  virtualisation.qemu.package = pkgs.qemu_9_2;

  # Networking and VM hardware accel as before
  virtualisation.qemu.networkingOptions = [
    "-netdev"
    "user,id=net0,net=10.0.2.0/24,hostfwd=tcp::2222-:22,hostfwd=tcp::9418-:9418"
    "-device"
    "virtio-net-pci,netdev=net0"
    "-device"
    "virtio-vga" # Use virtio GPU for guest graphics
  ];

  services.xserver = {
    enable = true;
    videoDrivers = [ "nvidia" ]; # Load proprietary Nvidia driver inside VM
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
  };

  hardware = {
    nvidia = {
      modesetting.enable = true; # Enable modesetting for NVIDIA DRM/KMS
      package =
        config.boot.kernelPackages.nvidiaPackages.stable; # Use stable nvidia driver
      prime = {
        sync.enable = true; # Enable PRIME Sync for tear-free rendering
        offload.enable = false; # Disable offload if you want direct GPU use
        reverseSync.enable = false;
        intelBusId =
          "PCI:0:2:0"; # Adjust according to your iGPU bus ID if hybrid (not needed if no iGPU)
        nvidiaBusId =
          "PCI:1:0:0"; # Your NVIDIA PCI address (adjust if different)
      };
    };
  };

  users.users.vmuser = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "yourpassword";
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelParams = [
    "nvidia_drm.modeset=1" # Enable DRM modesetting for NVIDIA
    "nouveau.modeset=0" # Disable Nouveau if conflicting
  ];

  system.stateVersion = "24.05"; # Adapt to your NixOS version

  virtualisation.qemu.networkingOptions = [
    "-netdev"
    "user,id=net0,net=10.0.2.0/24,hostfwd=tcp::2222-:22,hostfwd=tcp::9418-:9418"
    "-device"
    "virtio-net-pci,netdev=net0"
  ];

  # Optional: run Tailscale daemon inside VM for direct Tailscale network access
  systemd.services.tailscaled = {
    enable = true;
    description = "Tailscale daemon in VM";
    after = [ "network.target" ];
    serviceConfig = {
      ExecStart =
        "${pkgs.tailscale}/bin/tailscaled --state=/var/lib/tailscale/tailscaled.state";
      Restart = "on-failure";
    };
    wantedBy = [ "multi-user.target" ];
  };
}

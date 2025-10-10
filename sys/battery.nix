{ config, pkgs, system, lib, inputs, lix-module }: {
  ### Enable thermald for CPU thermal management
  services.thermald.enable = true;

  ### Enable TLP for dynamic power management
  services.tlp = {
    enable = true;
    settings = {
      # Platform power profiles
      PLATFORM_PROFILE_ON_AC = "performance";
      PLATFORM_PROFILE_ON_BAT = "balanced";

      # CPU frequency scaling governors
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      # CPU energy/performance policy
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

      # Turbo boost settings
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;

      # CPU performance percentage limits
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_BAT = 30;
      CPU_MIN_PERF_ON_BAT = 0;

      # Intel P-state driver operating mode
      CPU_DRIVER_OPMODE_ON_AC = "active";
      CPU_DRIVER_OPMODE_ON_BAT = "active";

      # Battery charge thresholds (prevents wear)
      STOP_CHARGE_THRESH_BAT1 = 80;

      # USB power management \u2014 disable autosuspend globally
      USB_AUTOSUSPEND = 0;
      USB_BLACKLIST_WWAN = 1;
      USB_EXCLUDE_BTUSB = 1;
      USB_EXCLUDE_PHONE = 1;
      USB_ALLOWLIST = "46d:c07e"; # Logitech mouse

      # Wi-Fi power saving
      WIFI_PWR_ON_AC = "off";
      WIFI_PWR_ON_BAT = "off";

      # Device state restoration
      RESTORE_DEVICE_STATE_ON_STARTUP = 0;
    };
  };

  ### NixOS Power Management global settings
  powerManagement = {
    enable = true;
    cpuFreqGovernor =
      "schedutil"; # adaptive, best all-round for battery + performance
    powertop.enable = true; # helps tune extra kernel-level power settings
  };

  ### Intel GPU tools for monitoring/diagnostics
  hardware.intel-gpu-tools.enable = true;
}

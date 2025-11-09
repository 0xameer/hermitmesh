{ lib, config, inputs, ... }:
let diskoLib = inputs.disko.lib;
in {
  options.disko.rootDisk = lib.mkOption {
    type = lib.types.str;
    default = "/dev/vda";
    description = "Primary disk device used by Disko (for VM or host).";
  };
  # I might use diskoLib for nodev
  # optional: let your runtime override this
  config = {
    # example default for virtual machine runtime
    disko.rootDisk = lib.mkDefault "/dev/vda";

  };
}

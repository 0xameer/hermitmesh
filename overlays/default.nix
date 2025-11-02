{ inputs, config, pkgs, lib, ... }: {
  nixpkgs.overlays = [

    (final: prev: {
      inherit (prev.lixPackageSets.stable)
        nixpkgs-review nix-eval-jobs nix-fast-build colmena;
    })
    # test again
    #  (final: prev: {
    #   qemu = prev.qemu.overrideAttrs (oldAttrs: let
    #     myPatch = prev.fetchpatch {
    #       name = "qemu-9p-performance-fix.patch";
    #       url = "https://gitlab.com/lheckemann/qemu/-/commit/ca8c4a95a320dba9854c3fd4159ff4f52613311f.patch";
    #       sha256 = "sha256-9jYpGmD28yJGZU4zlae9BL4uU3iukWdPWpSkgHHvOxI=";
    #     };
    #     alreadyPresent = builtins.elem myPatch (oldAttrs.patches or []);
    #     newPatches = if alreadyPresent then (oldAttrs.patches or []) else (oldAttrs.patches or []) ++ [myPatch];
    #   in {
    #     patches = newPatches;
    #   });
    # })

  ];

  nix.package = pkgs.lixPackageSets.stable.lix;
}

{ pkgs, lib, config, ... }:

# let
#   packageOverrides = super:
#     let self = super.pkgs;
#     in {
#       myHaskellEnv = self.haskellPackages.ghcWithHoogle (haskellPackages:
#         with haskellPackages; [
#           # libraries
#           arrows
#           async
#           cgi
#           criterion
#           # tools
#           #cabal-install
#           haskintex
#         ]);
#     };
# in
{

  #imports = [ ./serve-hoogle.nix ];
  # description = "Haskell documentation server";
  services.hoogle = {
    enable = true;
    packages = hp: with hp; [ turtle ];
    haskellPackages = pkgs.haskellPackages;
    #check toggle-hoogle.nix for project
  };

  # systemd.services.hoogle = {
  #   description = "Hoogle Haskell documentation server";
  #   after = [ "network.target" ];
  #   wantedBy = [ "multi-user.target" ];
  #   serviceConfig = {
  #     #ExecStart = "${pkgs.haskellPackages.hoogle}/bin/hoogle server";
  #     Restart = "on-failure";
  #     #User = "hoogle"; # optionally run as a specific user
  #     DynamicUser = false;
  #     #     ProtectHome = true;
  #     RuntimeDirectory = "hoogle";
  #     WorkingDirectory = "%t/hoogle";
  #   };
  #   enable = true;
  # };

}

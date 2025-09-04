# { pkgs ? import <nixpkgs> { } }:

# pkgs.stdenv.mkDerivation
# {
#   pname = "secretspec";
#   version = "v0.3.1";

#   src = pkgs.fetchFromGitHub {
#     owner = "cachix";
#     repo = "secretspec";
#     rev = "v0.3.1";
#     sha256 = "";

#   };

#   # Build instructions (if any) or set `dontBuild = true` if just copying.
#   #dontBuild = false;

#   installPhase = ''
#     mkdir -p $out
#     cp -r $src/. $out/
#   '';
# }
{ stdenv, fetchurl }:

stdenv.mkDerivation {
  pname = "secretspec";
  version = "v0.3.1";
  src = fetchurl {
    url =
      "https://github.com/cachix/secretspec/archive/refs/tags/v0.3.1.tar.gz";
    sha256 = "sha256-IBkNnbi7mtCIvWJGZ2DNw9+o6aB/eZwdNWZSCCmhkmI=";
  };

  installPhase = ''
    mkdir -p $out
    cp -r $src/. $out/
  '';
  buildInputs = [ dbus pkg-config ];

  # Additional build phases or variables
}

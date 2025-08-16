{ pkgs ? import <nixpkgs> { } }:

pkgs.stdenv.mkDerivation {
  pname = "secretspec";
  version = "1.0";

  src = pkgs.fetchFromGitHub {
    owner = "cachix";
    repo = "secretspec";
    rev = "0.3.1";
    sha256 = "sha256-1cbi4pkgrsjdrxfzll7xi7cl6c4fjrrcx1gapm0rmpk2gg6wa8p1";

  };

  # Build instructions (if any) or set `dontBuild = true` if just copying.
  dontBuild = true;

  installPhase = ''
    mkdir -p $out
    cp -r $src/. $out/
  '';
}

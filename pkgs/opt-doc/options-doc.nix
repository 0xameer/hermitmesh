{ lib, runCommand, nixosOptionsDoc, ... }:
let
  # evaluate our options
  eval = lib.evalModules {
    modules = [ ./options-a.nix ./options-b.nix ./options-c.nix ];
  };
  # generate our docs
  optionsDoc = nixosOptionsDoc { inherit (eval) options; };
  # create a derivation for capturing the markdown output
in
runCommand "options-doc.md" { } ''
  cat ${optionsDoc.optionsCommonMark} >> $out
''

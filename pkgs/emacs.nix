{ pkgs, lib, ... }:

let
  emacsBinary = pkgs.emacsUnstable.override {
    # Override options.
    withToolkitScrollBars = false;
    withXwidgets = true;
    withNativeComp = true;
    #withAthena = true;
  };

  emacsPkgs = pkgs.dontRecurseIntoAttrs (pkgs.emacsPackagesFor emacsBinary);

  unwrappedEmacs = (pkgs.emacsPackagesFor emacsBinary).emacsWithPackages (epkgs:
    [
      # Emacs packages here.
    ]);

  wrappedEmacs =
    let binPkgs = with pkgs; [ pandoc nixfmt ];
    in pkgs.symlinkJoin {
      name = "emacs-wrapped";
      paths = [ unwrappedEmacs ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        rm $out/bin/emacs-${emacsBinary.version};
        wrapProgram $out/bin/emacs --suffix PATH : "${lib.makeBinPath (binPkgs)}"
      '';
    };
in
{ inherit unwrappedEmacs wrappedEmacs; }

{ }: {
  copy-over-ssh-script = rec {
    name = "copy-over-ssh-path";
    source = builtins.readFile ./copy-over-ssh.sh;
    script = (pkgs.writeShellScriptBin name source).overrideAttrs (old: {
      buildCommand = ''
        ${old.buildCommand}
         patchShebangs $out'';
    });
    buildInputs = [ riscv-toolchain.newlib-nano ];
  };
}

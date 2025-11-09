# README

* TO build the vm

    ```nixos-rebuild build-vm --flake .#thinpadTest-vm```

## Reproducibly running processes in isolated namespaces

- To run apps in isolated environments, in N NixOs containers with containerd
runtime.

- git program module as Namespace routing example [^1].

* Tested language shells
  * Haskell :

  ```
  nix run .#nixosConfigurations.thinkpadTest-vm.config.system.build.vmWithDisko --impure -j 50
```

<!-- or equivalent in envrc file direnv -->

- TODO

  - A nix shim to intercept service mesh API
  - Integration of the mesh with the container test
  - Further modularization and less inline expansion in flake.
  - Runner service. [^2]

### CI

```
nix develop .#ci -c init-pg



- On a host machine.

```nix
git clone url ~/dot

nix develop .#dot

dot-apply

dot-sync


- if you clone by some other name, change the flake accordingly

####

### Custom functions for everyday utils

- *zsh* TAB my-

- *Emacs* M-x my/ , M-x my-

[^1]:  https://git.sr.ht/~carnotweat/hermitmesh/commit/53d6b0e9c1a825121359099c74b7bd63c476be90
[^2]: https://git.ins.jku.at/proj/digidow/gitlab-runner-nix-flake/-/blob/master/flake.nix?ref_type=heads

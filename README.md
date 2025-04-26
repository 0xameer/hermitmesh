# README

## first release of hermit mesh, shatring with my host system for reference

### try/test without install

- `nix run .#linuxVM`

- In a container

  - TODO

### Install

- Burn an ISO

  - `nix build .#nixosConfigutrations.machineIso.attr`

- On a host machine.

```nix
git clone url ~/dot

nix develop .#dot

dot-apply
```

- if you clone by some other name, change the flake accordingly

#### custom functions

- *zsh* TAB my-

- *Emacs* M-x my/ , M-x my-

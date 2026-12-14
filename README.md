# nix

NixOS configurations for my machines.

## Layout

```
flake.nix
modules/common/     shared by every host
  default.nix       kernel, console
  nix.nix           nix settings, nixpkgs, nix-ld
  packages.nix      system packages, rust toolchain
  fonts.nix
hosts/desktop/
  default.nix       boot, timezone, state version
  hardware-configuration.nix
  hardware.nix      cpu, firmware, gpu
  networking.nix
  users.nix
  gui.nix           ly, niri, firefox
  session.nix       dbus, gnome keyring, xdg, portals
  git.nix           git, ssh, commit signing, hooks
hosts/laptop/
  default.nix
```

## Usage

```sh
sudo nixos-rebuild switch --flake .#desktop
nix flake update
```

## Formatting

```sh
nix fmt
nix build .#checks.x86_64-linux.formatting
```

## Adding a host

1. Create `hosts/<name>/default.nix` and copy in its `hardware-configuration.nix`.
2. Add `<name>` to the list in `flake.nix`.

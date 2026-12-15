# nix

NixOS configurations for my machines.

## Layout

```
flake.nix
modules/common/     shared by every host
  default.nix       console
  system.nix        kernel, nixos-init, etc overlay, userborn, oomd, zram
  network.nix       resolved (cloudflare, dnssec, dns over tls), timesyncd
  security.nix      sudo-rs
  nix.nix           nix settings, nixpkgs, nix-ld
  packages.nix      system packages, cli tools, uutils, llvm, rust toolchain
  fonts.nix
hosts/desktop/
  default.nix       boot, timezone, state version
  hardware-configuration.nix
  hardware.nix      cpu, firmware, gpu
  kernel.nix        cachyos kernel from chaotic-nyx (bore, lto), parameters, sysctl
  chaotic.nix       chaotic-nyx module and cache, mesa-git, nix-git
  networking.nix    networkd, firewall
  users.nix
  shell.nix         nushell for vx, bash for everyone else (blesh, fzf, starship, zoxide)
  gui.nix           ly, niri-git, firefox-nightly
  session.nix       dbus, gnome keyring, polkit, xdg, portals
  audio.nix         pipewire, wireplumber
  virtualisation.nix kvm, libvirt
  tpm.nix           tpm2, pkcs11, openssl provider
  audit.nix         audit, auditd
  git.nix           git, ssh, commit signing, hooks
hosts/laptop/
  default.nix
```

## Usage

```sh
sudo nixos-rebuild boot --flake .#desktop
nix flake update
```

## Formatting and linting

```sh
nix fmt
nix build .#checks.x86_64-linux.{formatting,statix,deadnix}
```

nixfmt for formatting, statix for anti-patterns (settings in `statix.toml`,
which skips generated `hardware-configuration.nix` files), deadnix for unused
code. The pre-commit hook in `.git/hooks/pre-commit` runs `nix fmt` and the two
linters; it is not tracked, so recreate it in a fresh clone.

## Adding a host

1. Create `hosts/<name>/default.nix` and copy in its `hardware-configuration.nix`.
2. Add `<name>` to the list in `flake.nix`.

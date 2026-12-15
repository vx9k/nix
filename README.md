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
  pi-web.nix        local pi-web gateway (web search/fetch for pi)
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
  gaming.nix        steam, gamescope, gamemode, mangohud, war thunder (wt-nix)
  session.nix       dbus, gnome keyring, polkit, xdg, portals
  audio.nix         pipewire, wireplumber
  virtualisation.nix kvm, libvirt
  tpm.nix           tpm2, pkcs11, openssl provider
  audit.nix         audit, auditd
  git.nix           git, ssh, commit signing, hooks
hooks/
  pre-commit        nix fmt, statix, deadnix
```

## Usage

```sh
sudo nixos-rebuild boot --flake .#desktop
nix flake update
```

## Formatting and linting

```sh
nix fmt
nix flake check
```

nixfmt for formatting, statix for anti-patterns (settings in `statix.toml`,
which skips generated `hardware-configuration.nix` files), deadnix for unused
code. `nix flake check` runs all three and evaluates every host.

`hooks/pre-commit` runs both before each commit. Link it in a fresh clone:

```sh
ln -sf ../../hooks/pre-commit .git/hooks/pre-commit
```

## Adding a host

1. Create `hosts/<name>/default.nix` and copy in its `hardware-configuration.nix`.
2. Add `<name>` to the list in `flake.nix`.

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
  default.nix       boot loader, timezone, state version
  disko.nix         disk layout: esp + encrypted bcachefs pooled over ssd and hdd
  filesystems.nix   bcachefs support (out-of-tree module, stage 1 unlock)
  boot-splash.nix   plymouth, bgrt theme
  hardware-configuration.nix
  hardware.nix      cpu, firmware, gpu
  kernel.nix        cachyos-bore kernel from chaotic-nyx (gcc), parameters, sysctl
  chaotic.nix       chaotic-nyx module and cache, mesa-git, nix-git
  networking.nix    networkd, firewall
  users.nix
  shell.nix         nushell for vx, bash for everyone else (blesh, fzf, starship, zoxide)
  gui.nix           plasma 6, plasma login manager, kde defaults, firefox-nightly
  gaming.nix        steam, gamescope, gamemode, mangohud, war thunder (wt-nix)
  session.nix       dbus, kwallet, ssh-agent (ksshaskpass), xdg, portals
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

## Disk layout

`hosts/desktop/disko.nix` describes both disks; [disko](https://github.com/nix-community/disko)
partitions and formats them, and generates the `fileSystems` entries, so
`hardware-configuration.nix` has none.

| Disk | Partition | Contents |
| --- | --- | --- |
| SSD (`ssdDisk`) | `ESP`, 2G | vfat, `/boot`, discard |
| SSD (`ssdDisk`) | `root`, rest | bcachefs member, label `ssd`, discard |
| HDD (`hddDisk`) | `root`, all | bcachefs member, label `hdd` |

The two members form one encrypted bcachefs filesystem, `nixos`, mounted at
`/`, compressed with zstd. Writes go to the SSD (`foreground_target=ssd`) and
are moved to the HDD in the background (`background_target=hdd`); data read
from the HDD is cached on the SSD again (`promote_target=ssd`). Swap is zram
only.

At boot, stage 1 asks for the passphrase through plymouth, then mounts `/`
once both disks are present (it waits up to 30 s for a missing one).

## Installing

This wipes **both** disks. It is only for a fresh install: switching a system
installed on another layout to this configuration leaves it unbootable.

1. Boot the minimal unstable installer
   (`https://channels.nixos.org/nixos-unstable/latest-nixos-minimal-x86_64-linux.iso`)
   and pick the **"(Linux 7.x)"** boot entry, not the default "(Linux LTS)"
   one: only the latest-kernel entry has bcachefs. Check with
   `sudo modprobe bcachefs`.
2. Get this repository onto the installer and `cd` into it.
3. Write the passphrase to the file disko reads it from (one line; the
   trailing newline is dropped, so `echo` is fine):

   ```sh
   read -rs pass && echo "$pass" > /tmp/disk.key && unset pass
   ```

4. Partition, format and mount at `/mnt`. To use other disks, add
   `--arg ssdDisk '"/dev/disk/by-id/..."'` and/or
   `--arg hddDisk '"/dev/disk/by-id/..."'`:

   ```sh
   sudo nix --extra-experimental-features 'nix-command flakes' \
     run github:nix-community/disko -- \
     --mode destroy,format,mount hosts/desktop/disko.nix
   ```

5. Install, copy the repository over, and clean up:

   ```sh
   sudo nixos-install --flake .#desktop
   sudo cp -r . /mnt/home/vx/.nixos
   shred -u /tmp/disk.key
   ```

6. Reboot. Plymouth asks for the passphrase. After logging in, take
   ownership of the copied repository: `sudo chown -R vx: ~/.nixos`.

The filesystem is mounted by its UUID, which disko derives from the name
`nixos`, so the installed configuration does not depend on the disk paths.

## Desktop

KDE Plasma 6 on Wayland, logged into from Plasma Login Manager (not SDDM).
Defaults that NixOS has no option for are written to `/etc/xdg` (latam
layout, NumLock on, flat mouse acceleration, poopterm as the terminal,
notifications over fullscreen windows); KDE reads them after `~/.config`, so
anything changed in System Settings wins.

KWallet is unlocked with the login password through PAM. On the first login
ksecretd creates the `kdewallet` wallet with that password; keep the two the
same, or the wallet asks for its own password after login. KWallet also
serves `org.freedesktop.secrets`, so libsecret apps store their secrets there.

SSH keys go through OpenSSH's agent. At login `ssh-add` loads `~/.ssh/id_*`
and `ksshaskpass` asks for the passphrase once; tick "Remember password" to
keep it in KWallet.

Clip shortcuts (`clipping.nix`), changeable in System Settings > Keyboard >
Shortcuts > Clips:

| Key | Action |
| --- | --- |
| Numpad Enter | save the last 30 s to `~/Videos/Clips`, copy it to the clipboard |
| Numpad - | turn the replay buffer off/on |
| Numpad * | open `~/Videos/Clips` |
| Numpad / | show whether the replay buffer is on |

### Moving over from niri

Settings from the niri setup that live in the home directory and are no
longer used can be removed after the first Plasma login: `~/.config/niri`,
`~/.local/share/keyrings` (gnome-keyring: move any secrets you still need to
KWallet first, e.g. with Seahorse before switching), and
`~/.config/gpu-screen-recorder` (the portal asks for the screen again).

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

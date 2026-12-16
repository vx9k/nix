# Root is an encrypted, multi-device bcachefs (layout in ./disko.nix). The
# systemd stage 1 (the only initrd NixOS has now) runs an unlock-bcachefs--
# unit that asks for the passphrase through plymouth (./boot-splash.nix), and
# mount.bcachefs waits up to 30 s for every member device to appear.
#
# bcachefs is out of tree since 6.18: supportedFilesystems pulls in the
# module that bcachefs-tools builds against boot.kernelPackages.
#
# Swap stays on zram only (modules/common/zram.nix); there is no disk swap.
{
  boot.supportedFilesystems.bcachefs = true;
}

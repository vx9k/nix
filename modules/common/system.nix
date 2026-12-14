{ pkgs, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_latest;

  system = {
    nixos-init.enable = true;
    etc.overlay.enable = true;
  };

  services.userborn.enable = true;

  systemd.oomd = {
    enable = true;
    enableRootSlice = true;
    enableSystemSlice = true;
    enableUserSlices = true;
  };

  zramSwap.enable = true;
}

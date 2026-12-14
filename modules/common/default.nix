# Settings shared by every host.
{ pkgs, ... }:

{
  imports = [
    ./fonts.nix
    ./nix.nix
    ./packages.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  console.keyMap = "la-latin1";
}

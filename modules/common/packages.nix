{ lib, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    ffmpeg
    git
    lm_sensors
    neovim
    pciutils
    usbutils
    wget

    (lib.hiPrio uutils-coreutils-noprefix)
    (lib.hiPrio uutils-diffutils)
    (lib.hiPrio uutils-findutils)

    (fenix.complete.withComponents [
      "cargo"
      "clippy"
      "rust-src"
      "rustc"
      "rustfmt"
    ])
  ];
}

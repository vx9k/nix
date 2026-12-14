{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    ffmpeg
    git
    lm_sensors
    neovim
    pciutils
    usbutils
    wget

    (fenix.complete.withComponents [
      "cargo"
      "clippy"
      "rust-src"
      "rustc"
      "rustfmt"
    ])
  ];
}

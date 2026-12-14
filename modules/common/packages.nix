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

    # Rust toolchain (from the fenix overlay).
    (fenix.complete.withComponents [
      "cargo"
      "clippy"
      "rust-src"
      "rustc"
      "rustfmt"
    ])
  ];
}

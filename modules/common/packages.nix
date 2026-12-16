{
  inputs,
  lib,
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    bubblewrap
    bat
    dust
    eza
    fd
    ffmpeg
    fzf
    gh
    git
    hyperfine
    jq
    lm_sensors
    neovim
    pciutils
    ripgrep
    tealdeer
    usbutils
    wget

    # LLVM toolchain
    llvmPackages_latest.clang
    llvmPackages_latest.clang-tools
    llvmPackages_latest.lld
    llvmPackages_latest.lldb
    llvmPackages_latest.llvm
    zig
    zls

    # Build systems
    cmake
    meson
    ninja
    pkg-config

    # Debugging and tracing
    gdb
    ltrace
    strace
    valgrind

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

    # Web development. npm ships with Node.js.
    nodejs_latest
    pnpm
    eslint

    python3

    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi
  ];
}

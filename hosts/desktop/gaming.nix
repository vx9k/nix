{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  customPrism = pkgs.prismlauncher.override {
    jdks = [
      pkgs.graalvmPackages.graalvm-oracle # Primary JDK 25 (Graal JIT + GenZGC)
    ];
    additionalLibraries = [
      pkgs.wayland
      pkgs.libxkbcommon
      pkgs.libdecor
      pkgs.glfw3-minecraft # Patched GLFW with Wayland windowing & cursor grab fixes
    ];
  };
in
{
  # https://github.com/vx9k/wt-nix
  imports = [ inputs.wt-nix.nixosModules.default ];

  # Allow unfree specifically for graalvm-oracle without opening the whole repo if you prefer
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "graalvm-oracle"
      "steam"
      "steam-original"
      "steam-unwrapped"
      "steam-run"
    ];

  programs = {
    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      protontricks.enable = true;
      # Lets Steam Input drive the mouse and keyboard under Wayland
      extest.enable = true;
      # Big Picture session in gamescope, selectable from ly
      gamescopeSession.enable = true;
    };

    warthunder = {
      enable = true;
      # Peer-to-peer game downloads (TCP + uTP on 27032, LAN discovery on 6771)
      openFirewall = true;
    };

    gamescope.enable = true;
    gamemode = {
      enable = true;
      settings = {
        general = {
          renice = 10;
          softrealtime = "auto";
        };
        gpu = {
          apply_gpu_optimisations = "accept-responsibility";
          gpu_device = 0;
          amd_performance_level = "high";
        };
      };
    };
  };

  users.users.vx.extraGroups = [ "gamemode" ];

  environment.systemPackages = [
    pkgs.mangohud
    pkgs.glfw3-minecraft
    customPrism
  ];
}

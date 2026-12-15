{ inputs, pkgs, ... }:

{
  # https://github.com/chaotic-cx/nyx
  # Adds Chaotic's overlay and its binary cache. The overlay builds against
  # Chaotic's own nixpkgs pin, which is what the cache holds.
  imports = [ inputs.chaotic.nixosModules.default ];

  chaotic.mesa-git = {
    # mesa_git and mesa32_git as hardware.graphics.package{,32}. Also adds a
    # "stable-mesa" boot entry to fall back on.
    enable = true;
    # The module overrides hardware.graphics.extraPackages with this list,
    # so the ROCm OpenCL runtime that amdgpu.opencl adds has to be repeated.
    extraPackages = with pkgs.rocmPackages; [
      clr
      clr.icd
    ];
  };

  nix.package = pkgs.nix_git;
}

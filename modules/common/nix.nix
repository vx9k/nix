{ inputs, ... }:

{
  nix = {
    settings = {
      auto-optimise-store = true;
      experimental-features = [
        "auto-allocate-uids"
        "blake3-hashes"
        "ca-derivations"
        "cgroups"
        "flakes"
        "git-hashing"
        "nix-command"
      ];
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };

    gc.automatic = true;
    optimise.automatic = true;
  };

  nixpkgs = {
    config.allowUnfree = true;
    overlays = [ inputs.fenix.overlays.default ];
  };

  programs.nix-ld.enable = true;
}

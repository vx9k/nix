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

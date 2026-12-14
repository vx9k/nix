{
  description = "NixOS configurations";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    poopterm = {
      url = "github:poopware-laboratories/poopterm";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Not following our nixpkgs: the kernel patches are tied to its own pin,
    # and only the pinned build is in the binary cache.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Not following our nixpkgs, so the builds match numtide's binary cache.
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      mkHost =
        name:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./modules/common
            ./hosts/${name}
          ];
        };
    in
    {
      nixosConfigurations = nixpkgs.lib.genAttrs [
        "desktop"
        "laptop"
      ] mkHost;

      formatter.${system} = pkgs.nixfmt-tree.override {
        settings.tree-root-file = "flake.nix";
      };

      checks.${system}.formatting =
        pkgs.runCommand "formatting" { nativeBuildInputs = [ pkgs.nixfmt ]; }
          ''
            find ${self} -name '*.nix' -exec nixfmt --check {} +
            touch $out
          '';
    };
}

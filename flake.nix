{
  description = "NixOS configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    poopterm = {
      url = "github:poopware-laboratories/poopterm";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Not following our nixpkgs: only builds against Chaotic's own pin are in
    # its binary cache. nyxpkgs-unstable is the branch that is always cached.
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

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

      checks.${system} =
        let
          check =
            name: tool: command:
            pkgs.runCommand name { nativeBuildInputs = [ tool ]; } ''
              cd ${self}
              ${command}
              touch $out
            '';
        in
        {
          formatting = check "formatting" pkgs.nixfmt "find . -name '*.nix' -exec nixfmt --check {} +";
          # Anti-patterns; settings and ignored files in statix.toml.
          statix = check "statix" pkgs.statix "statix check --config statix.toml .";
          # Unused bindings and arguments.
          deadnix = check "deadnix" pkgs.deadnix "deadnix --fail .";
        };
    };
}

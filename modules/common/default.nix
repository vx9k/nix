{
  imports = [
    ./fonts.nix
    ./network.nix
    ./nix.nix
    ./packages.nix
    ./security.nix
    ./system.nix
    ./zram.nix
  ];

  console.keyMap = "la-latin1";
}

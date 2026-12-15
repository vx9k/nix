{
  imports = [
    ./fonts.nix
    ./network.nix
    ./nix.nix
    ./packages.nix
    ./pi-web.nix
    ./security.nix
    ./system.nix
    ./zram.nix
  ];

  console.keyMap = "la-latin1";
}

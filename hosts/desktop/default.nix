{
  imports = [
    ./hardware-configuration.nix
    ./hardware.nix
    ./networking.nix
    ./users.nix
    ./gui.nix
    ./git.nix
    ./session.nix
  ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  time.timeZone = "America/Montevideo";

  system.stateVersion = "27.05";
}

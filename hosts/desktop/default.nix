{
  imports = [
    ./hardware-configuration.nix
    ./hardware.nix
    ./networking.nix
    ./users.nix
    ./shell.nix
    ./gui.nix
    ./gaming.nix
    ./git.nix
    ./session.nix
    ./kernel.nix
    ./chaotic.nix
    ./audio.nix
    ./virtualisation.nix
    ./tpm.nix
    ./audit.nix
  ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  time.timeZone = "America/Montevideo";

  system.stateVersion = "27.05";
}

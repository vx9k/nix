{ inputs, ... }:

{
  imports = [
    inputs.disko.nixosModules.disko
    (import ./disko.nix { })
    ./filesystems.nix
    ./boot-splash.nix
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
    ./power.nix
    ./chaotic.nix
    ./audio.nix
    ./clipping.nix
    ./virtualisation.nix
    ./tpm.nix
    ./audit.nix
  ];

  boot.loader = {
    systemd-boot = {
      enable = true;
      # Generations shown in the boot menu. Each also gets a stable-mesa entry.
      configurationLimit = 3;
    };
    efi.canTouchEfiVariables = true;
  };

  time.timeZone = "America/Montevideo";

  system.stateVersion = "27.05";
}

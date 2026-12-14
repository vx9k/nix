{
  imports = [
    ./hardware-configuration.nix
    ./hardware.nix
    ./networking.nix
    ./users.nix
    ./gui.nix
    ./git.nix
  ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  time.timeZone = "America/Montevideo";

  # First NixOS release installed on this machine. Do not change it;
  # see https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
  system.stateVersion = "27.05";
}

{
  imports = [
    # Copy this in from the laptop's /etc/nixos/hardware-configuration.nix.
    ./hardware-configuration.nix
  ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  networking.networkmanager.enable = true;

  # First NixOS release installed on this machine. Do not change it;
  # see https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
  system.stateVersion = "27.05";
}

{ inputs, pkgs, ... }:

{
  # https://github.com/vx9k/wt-nix
  imports = [ inputs.wt-nix.nixosModules.default ];

  programs = {
    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      protontricks.enable = true;
      # Lets Steam Input drive the mouse and keyboard under Wayland
      extest.enable = true;
      # Big Picture session in gamescope, selectable from ly
      gamescopeSession.enable = true;
    };

    warthunder = {
      enable = true;
      # Peer-to-peer game downloads (TCP + uTP on 27032, LAN discovery on 6771)
      openFirewall = true;
    };

    gamescope.enable = true;
    gamemode.enable = true;
  };

  users.users.vx.extraGroups = [ "gamemode" ];

  environment.systemPackages = [ pkgs.mangohud ];
}

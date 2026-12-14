{ pkgs, ... }:

{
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

    gamescope.enable = true;
    gamemode.enable = true;
  };

  users.users.vx.extraGroups = [ "gamemode" ];

  environment.systemPackages = [ pkgs.mangohud ];
}

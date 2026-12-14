{ pkgs, ... }:

{
  services.displayManager.ly.enable = true;

  programs = {
    niri.enable = true;

    firefox = {
      enable = true;
      preferences = {
        "gfx.font_rendering.cleartype_params.rendering_mode" = 2;
        "gfx.webrender.quality.force-subpixel-aa-where-possible" = false;

        "font.name.sans-serif.x-western" = "Inter";
        "font.name.serif.x-western" = "Source Serif 4";
        "font.name.monospace.x-western" = "JetBrainsMono Nerd Font";
      };
    };

    obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [
        obs-pipewire-audio-capture
        wlrobs
      ];
    };
  };

  # niri reads this when ~/.config/niri/config.kdl does not exist.
  environment.etc."niri/config.kdl".source = ./niri/config.kdl;

  environment.systemPackages = with pkgs; [
    cliphist
    playerctl
    wayland-utils
    wev
    wl-clipboard
    wlr-randr
    wtype
    # niri spawns it on demand to run X11 apps
    xwayland-satellite
  ];
}

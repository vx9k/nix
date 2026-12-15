{ inputs, pkgs, ... }:

{
  services = {
    displayManager.ly.enable = true;
    flatpak.enable = true;

    gnome = {
      # Nautilus search and recent files
      localsearch.enable = true;
      tinysparql.enable = true;
      # Spacebar quick preview in Nautilus
      sushi.enable = true;
    };
  };

  # NixOS does not manage Flatpak remotes, so add Flathub at boot.
  systemd.services.flatpak-flathub = {
    description = "Add the Flathub Flatpak remote";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    path = [ pkgs.flatpak ];
    serviceConfig.Type = "oneshot";
    script = ''
      flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    '';
  };

  programs = {
    niri = {
      enable = true;
      package = pkgs.niri_git;
    };

    firefox = {
      enable = true;
      package = pkgs.firefox_nightly;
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

  xdg.mime.defaultApplications."inode/directory" = "org.gnome.Nautilus.desktop";

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    adwaita-icon-theme-legacy
    hicolor-icon-theme

    nautilus
    # Video and ebook thumbnails in Nautilus
    ffmpegthumbnailer
    gnome-epub-thumbnailer

    cliphist
    inputs.poopterm.packages.${pkgs.stdenv.hostPlatform.system}.default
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

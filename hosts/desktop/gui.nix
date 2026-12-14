# Graphical session: login manager, compositor and desktop apps.
{
  services.displayManager.ly.enable = true;

  programs = {
    niri.enable = true;

    firefox = {
      enable = true;
      preferences = {
        # Force grayscale antialiasing (no orange/blue fringing).
        "gfx.font_rendering.cleartype_params.rendering_mode" = 2;
        "gfx.webrender.quality.force-subpixel-aa-where-possible" = false;

        # Default font mappings.
        "font.name.sans-serif.x-western" = "Inter";
        "font.name.serif.x-western" = "Source Serif 4";
        "font.name.monospace.x-western" = "JetBrainsMono Nerd Font";
      };
    };
  };
}

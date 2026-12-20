{ lib, pkgs, ... }:

{
  fonts = {
    enableDefaultPackages = true;
    enableGhostscriptFonts = true;

    fontDir = {
      enable = true;
      decompressFonts = true;
    };

    fontconfig = {
      enable = true;
      cache32Bit = true;
      subpixel.rgba = "none";

      hinting = {
        enable = true;
        style = "slight";
      };

      # mkBefore: desktop modules (Plasma: Noto Sans, Hack) add their own,
      # which stay after these as fallbacks.
      defaultFonts = lib.mapAttrs (_: lib.mkBefore) {
        sansSerif = [ "Inter" ];
        serif = [ "Source Serif 4" ];
        monospace = [ "JetBrainsMono Nerd Font" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };

    packages = with pkgs; [
      inter
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      noto-fonts-lgc-plus
      source-serif
    ];
  };
}

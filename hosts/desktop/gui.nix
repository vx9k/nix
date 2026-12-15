{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  # Locked about:config prefs. Performance ones are adapted from Betterfox's
  # Fastfox (v154), checked against Firefox 164's defaults, plus tweaks for
  # this machine (RX 6500 XT, Wayland, 31 GB RAM, cache on SSD).
  firefoxPrefs = {
    # Fonts
    "gfx.webrender.quality.force-subpixel-aa-where-possible" = false;
    "font.name.sans-serif.x-western" = "Inter";
    "font.name.serif.x-western" = "Source Serif 4";
    "font.name.monospace.x-western" = "JetBrainsMono Nerd Font";

    # Rendering and image decoding
    "gfx.content.skia-font-cache-size" = 20; # MB, default 5
    "image.mem.decode_bytes_at_a_time" = 32768; # default 16384

    # Media buffering
    "media.cache_readahead_limit" = 3600; # seconds, default 60
    "media.cache_resume_threshold" = 1800; # seconds, default 30
    "media.memory_caches_combined_limit_kb" = 1048576; # default 524288

    # Caches
    "browser.cache.memory.capacity" = 262144; # KB, default -1 (auto, ~32 MB)
    "browser.cache.disk.smart_size.enabled" = false;
    "browser.cache.disk.capacity" = 1048576; # KB, default 256000

    # Network concurrency
    "network.buffer.cache.size" = 65535; # default 32768
    "network.buffer.cache.count" = 48; # default 24
    "network.http.max-connections" = 1800; # default 900
    "network.http.max-persistent-connections-per-server" = 10; # default 6
    "network.http.max-urgent-start-excessive-connections-per-host" = 5; # default 3
    "network.http.request.max-start-delay" = 5; # default 10

    # Scrolling: Smoothfox's "Natural Smooth Scrolling V3" for 120 Hz+, close
    # to Chrome's. Nightly already has MSD physics on; this softens the
    # springs. Float prefs are strings in Firefox.
    "general.smoothScroll.msdPhysics.enabled" = true;
    "general.smoothScroll.msdPhysics.continuousMotionMaxDeltaMS" = 12; # default 120
    "general.smoothScroll.msdPhysics.motionBeginSpringConstant" = 600; # default 1250
    "general.smoothScroll.msdPhysics.regularSpringConstant" = 650; # default 1000
    "general.smoothScroll.msdPhysics.slowdownMinDeltaMS" = 25; # default 12
    "general.smoothScroll.msdPhysics.slowdownMinDeltaRatio" = "2"; # default 1.3
    "general.smoothScroll.msdPhysics.slowdownSpringConstant" = 250; # default 2000
    "general.smoothScroll.currentVelocityWeighting" = "1"; # default 0.25
    "general.smoothScroll.stopDecelerationWeighting" = "1"; # default 0.4
    # 3x wheel speed. Setting this turns off the GTK system scroll override,
    # which otherwise scrolls at 2x while this is left at 100.
    "mousewheel.default.delta_multiplier_y" = 300;

    # Navi 24 decodes H.264, HEVC and VP9 but not AV1. Without AV1, sites
    # serve VP9, which the GPU decodes instead of the CPU.
    "media.av1.enabled" = false;
    # Experimental: export Vulkan Video decoder output zero-copy as DRM PRIME.
    # Vulkan decode itself is already on in Nightly.
    "media.hardware-video-decoding-vulkan.direct-export.enabled" = true;
    # Experimental on Linux (bug 1927058): run GPU work in its own process,
    # so a driver crash restarts that process instead of the browser.
    "layers.gpu-process.enabled" = true;

    # Audio, matched to the PipeWire graph in audio.nix (fixed 192 kHz,
    # quantum 1024). Media playback already opens streams at the content's
    # own rate and leaves resampling to PipeWire. Web Audio and WebRTC run
    # at cubeb's preferred rate, the server's 192 kHz unless forced; at
    # 48 kHz they do a quarter of the work and PipeWire's quality-14
    # resampler upsamples instead of Firefox's.
    "media.cubeb.force_sample_rate" = 48000;
  };

  # Set with pref() rather than lockPref(): Firefox ignores these unless they
  # are user values (Preferences::HasUserValue in CubebUtils.cpp).
  firefoxUserPrefs = {
    # Web Audio and WebRTC buffer: 256 frames at 48 kHz is 5.33 ms, one
    # PipeWire quantum (1024 at 192 kHz). Default 512.
    "media.cubeb_latency_mtg_frames" = 256;
  };

  prefLines =
    fn: prefs:
    lib.concatStrings (
      lib.mapAttrsToList (name: value: ''
        ${fn}(${builtins.toJSON name}, ${builtins.toJSON value});
      '') prefs
    );
in
{
  services = {
    displayManager.ly = {
      enable = true;
      settings = {
        tty = 2;
      };
    };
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
      # Set through AutoConfig rather than `preferences`: that option goes
      # through the enterprise policy, which rejects any pref outside an
      # allowlist (font.*, image.* and others), and applies too late for
      # prefs Firefox reads once at startup.
      autoConfig = prefLines "lockPref" firefoxPrefs + prefLines "pref" firefoxUserPrefs;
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

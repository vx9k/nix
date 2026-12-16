{ pkgs, ... }:

{
  services = {
    dbus = {
      enable = true;
      implementation = "broker";
    };

    psd = {
      enable = true;
      resyncTimer = "30min";
    };

    gnome = {
      gnome-keyring.enable = true;
      gcr-ssh-agent.enable = true;
    };

    gvfs.enable = true;
    udisks2.enable = true;
  };

  security = {
    polkit.enable = true;
    soteria.enable = true;

    pam.services = {
      login.enableGnomeKeyring = true;
      ly.enableGnomeKeyring = true;
    };
  };

  programs = {
    dconf.enable = true;
    seahorse.enable = true;
  };

  xdg = {
    autostart.enable = true;
    icons.enable = true;
    menus.enable = true;
    mime.enable = true;
    sounds.enable = true;

    portal = {
      enable = true;
      xdgOpenUsePortal = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-gnome
        xdg-desktop-portal-gtk
      ];
    };

    terminal-exec = {
      enable = true;
      settings.default = [ "poopterm.desktop" ];
    };
  };

  environment.systemPackages = with pkgs; [
    xdg-user-dirs
    xdg-utils
  ];

  # Notification pop-ups (clip toasts, niri screenshots, apps). Layer overlay
  # draws them above fullscreen games too.
  systemd.user.services.mako = {
    description = "Notification daemon";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "dbus";
      BusName = "org.freedesktop.Notifications";
      ExecStart = "${pkgs.mako}/bin/mako --config ${pkgs.writeText "mako-config" ''
        font=Inter 11
        background-color=#1e1e2ef0
        text-color=#cdd6f4
        border-color=#89b4fa
        border-size=2
        border-radius=10
        padding=12,14
        outer-margin=20
        margin=8
        width=340
        icons=0
        layer=overlay
        anchor=top-right
        default-timeout=5000

        [urgency=critical]
        border-color=#f38ba8
        default-timeout=10000

        [app-name=Clips]
        border-color=#a6e3a1
        default-timeout=3000

        [app-name=Clips urgency=critical]
        border-color=#f38ba8
        default-timeout=6000
      ''}";
      Restart = "on-failure";
    };
  };

  systemd.user.services.xdg-user-dirs = {
    description = "Create XDG user directories";
    wantedBy = [ "graphical-session-pre.target" ];
    before = [ "graphical-session-pre.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.xdg-user-dirs}/bin/xdg-user-dirs-update";
    };
  };
}

{ lib, pkgs, ... }:

# Session services around Plasma (gui.nix). Plasma itself brings the polkit
# agent (polkit-kde-agent), notifications (plasmashell), the KDE portal and
# KWallet, which also serves the Secret Service API (org.freedesktop.secrets)
# for libsecret apps.
#
# KWallet is unlocked at login: pam_kwallet5 runs in the "login" PAM stack,
# which plasmalogin's includes, and passes the password to ksecretd. On the
# first login ksecretd creates the "kdewallet" wallet with that password; it
# only stays in step with the login password while the two are the same.
let
  ksshaskpass = lib.getExe' pkgs.kdePackages.ksshaskpass "ksshaskpass";
in
{
  services.dbus = {
    enable = true;
    implementation = "broker";
  };

  programs.ssh = {
    # OpenSSH's agent, socket at $XDG_RUNTIME_DIR/ssh-agent. Passphrases are
    # asked with ksshaskpass (the plasma6 module's askPassword), which can
    # keep them in KWallet.
    startAgent = true;
    enableAskPassword = true;
    # Before any Host block, so it applies to every host.
    extraConfig = lib.mkBefore ''
      AddKeysToAgent yes
    '';
  };

  systemd.user.services = {
    # The agent's socket for everything the session starts. The NixOS module
    # only exports it from /etc/profile, which nushell does not read.
    ssh-agent.serviceConfig.ExecStartPost = "${pkgs.systemd}/bin/systemctl --user set-environment SSH_AUTH_SOCK=%t/ssh-agent";

    # Load the default keys (~/.ssh/id_*) at login. ksshaskpass takes the
    # passphrase from KWallet; the first time it asks, with "Remember
    # password" to store it there.
    ssh-add = {
      description = "Add SSH keys to the agent";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      requires = [ "ssh-agent.service" ];
      after = [
        "graphical-session.target"
        "ssh-agent.service"
        "plasma-kwallet-pam.service"
      ];
      environment = {
        SSH_AUTH_SOCK = "%t/ssh-agent";
        SSH_ASKPASS = ksshaskpass;
        SSH_ASKPASS_REQUIRE = "force";
      };
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.openssh}/bin/ssh-add -q";
        # 1: no keys to add.
        SuccessExitStatus = 1;
      };
    };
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
    };

    terminal-exec = {
      enable = true;
      settings.default = [ "poopterm.desktop" ];
    };
  };

  # xdg-user-dirs creates the XDG user directories at login, through its
  # autostart entry.
  environment.systemPackages = with pkgs; [
    xdg-user-dirs
    xdg-utils
  ];
}

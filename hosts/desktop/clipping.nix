# Clipping: a 30 second replay buffer that is always running, saved from
# niri binds on the numpad (see niri/config.kdl). niri handles the binds itself,
# so they work whatever window has focus, Flatpak games (Sober) included,
# which OBS hotkeys do not on Wayland.
#
# The RX 6500 XT (Navi 24) has no hardware video encoder, so this encodes
# H.264 on the CPU with x264.
#
# Size: clips are posted to Discord/Fluxer, so a 30 second clip has to stay
# under 25 MB. A save starts on a keyframe (every 2 s), so a clip can run to
# about 32 s: (5500 + 128) kbit/s * 32 s / 8 = 22.5 MB, which leaves headroom
# for the MP4 container.
{ pkgs, ... }:

let
  seconds = 30;
  videoKbps = 5500;
  audioKbps = 128;

  socket = "$XDG_RUNTIME_DIR/gsr-replay.sock";
  clipDir = "$HOME/Videos/Clips";
  sounds = "/run/current-system/sw/share/sounds/freedesktop/stereo";

  replay = pkgs.writeShellApplication {
    name = "clip-replay";
    runtimeInputs = [ pkgs.gpu-screen-recorder ];
    text = ''
      mkdir -p "${clipDir}"
      rm -f "${socket}"
      # Portal capture, not KMS: it honours niri's block-out-from "screencast"
      # rules (the keyring window). The portal asks which screen to record
      # once and keeps the choice in ~/.config/gpu-screen-recorder/.
      exec gpu-screen-recorder \
        -w portal -restore-portal-session yes \
        -encoder cpu -k h264 -c mp4 -f 60 \
        -bm cbr -q ${toString videoKbps} \
        -ffmpeg-video-opts "preset=veryfast" \
        -a default_output -ac aac -ab ${toString audioKbps} \
        -r ${toString seconds} \
        -o "${clipDir}" \
        -ipc "${socket}"
    '';
  };

  # Toasts go through mako (session.nix), which draws above fullscreen games.
  notify = "notify-send --app-name=Clips --transient --expire-time=3000";

  save = pkgs.writeShellApplication {
    name = "clip-save";
    runtimeInputs = with pkgs; [
      coreutils
      gpu-screen-recorder
      libnotify
      pipewire
      systemd
      wl-clipboard
    ];
    text = ''
      if ! path=$(gsr-cli -ipc "${socket}" save-replay ${toString seconds}); then
        pw-play "${sounds}/dialog-warning.oga" &
        if systemctl --user is-active --quiet clip-replay.service; then
          ${notify} --urgency=critical "Clip failed"
        else
          ${notify} --urgency=critical "Clipping is off"
        fi
        exit 1
      fi
      # Copy the clip as a file, ready to paste into Discord/Fluxer.
      printf 'file://%s\n' "$path" | wl-copy --type text/uri-list
      pw-play "${sounds}/camera-shutter.oga" &

      bytes=$(stat -c %s "$path")
      size="$((bytes / 1000000)).$((bytes / 100000 % 10)) MB"
      if [ "$bytes" -gt 25000000 ]; then
        ${notify} --urgency=critical "Clip saved | $size (too big)"
      else
        ${notify} "Clip saved | $size"
      fi
    '';
  };

  toggle = pkgs.writeShellApplication {
    name = "clip-toggle";
    runtimeInputs = with pkgs; [
      pipewire
      systemd
    ];
    text = ''
      if systemctl --user is-active --quiet clip-replay.service; then
        systemctl --user stop clip-replay.service
        pw-play "${sounds}/service-logout.oga"
      else
        systemctl --user start clip-replay.service
        pw-play "${sounds}/service-login.oga"
      fi
    '';
  };

  # Prints the state, and shows it as a toast (Numpad /).
  status = pkgs.writeShellApplication {
    name = "clip-status";
    runtimeInputs = with pkgs; [
      coreutils
      libnotify
      systemd
    ];
    text = ''
      if systemctl --user is-active --quiet clip-replay.service; then
        since=$(systemctl --user show clip-replay.service -p ActiveEnterTimestamp --value)
        # Seconds a save would capture: time running, up to the buffer length.
        ready=$(( $(date +%s) - $(date -d "$since" +%s) ))
        if [ "$ready" -gt ${toString seconds} ]; then ready=${toString seconds}; fi
        msg="Clipping on | $ready s ready"
      else
        msg="Clipping off"
      fi
      echo "$msg"
      ${notify} "$msg" || true
    '';
  };

  # Toasts for the buffer starting and stopping, from systemd, so they also
  # show at login and when it crashes, not only from the toggle bind.
  onStart = pkgs.writeShellScript "clip-replay-on" ''
    ${pkgs.libnotify}/bin/${notify} "Clipping on" || true
  '';
  onStop = pkgs.writeShellScript "clip-replay-off" ''
    if [ "$SERVICE_RESULT" = success ]; then
      ${pkgs.libnotify}/bin/${notify} "Clipping off" || true
    else
      ${pkgs.libnotify}/bin/${notify} --urgency=critical "Clipping crashed" || true
    fi
  '';
in
{
  environment.systemPackages = [
    pkgs.gpu-screen-recorder
    save
    toggle
    status
  ];

  systemd.user.services.clip-replay = {
    description = "Replay buffer for clips";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [
      "graphical-session.target"
      "xdg-desktop-portal.service"
      "mako.service"
    ];
    serviceConfig = {
      ExecStart = "${replay}/bin/clip-replay";
      ExecStartPost = onStart;
      ExecStopPost = onStop;
      Restart = "on-failure";
      RestartSec = 5;
      # Its clean stop; SIGTERM would count as a crash in the toast.
      KillSignal = "SIGINT";
      # Below the game in CPU priority, the encode can drop frames, not the game.
      Nice = 5;
    };
  };
}

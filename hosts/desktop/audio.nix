let
  rate = 192000;

  rtArgs = {
    "nice.level" = -11;
    "rt.prio" = 88;
    "rt.time.soft" = -1;
    "rt.time.hard" = -1;
    "rlimits.enabled" = true;
    "rtportal.enabled" = true;
    "rtkit.enabled" = true;
    "uclamp.min" = 0;
    "uclamp.max" = 1024;
  };

  # No "node.autoconnect" here: stream.properties apply to every pw_stream,
  # video included. Forcing it on the compositor's screencast source makes WirePlumber
  # look for a sink to link it to, fail with "no target node available",
  # and error the stream, which leaves the viewer on a black screen.
  streamProperties = {
    "resample.quality" = 14;
    "channelmix.normalize" = false;
    "channelmix.mix-lfe" = false;
    "channelmix.upmix" = false;
    "dither.noise" = 0;
  };
in
{
  security = {
    rtkit = {
      enable = true;
      args = [
        "--our-realtime-priority=90"
        "--max-realtime-priority=89"
        "--min-nice-level=-19"
      ];
    };

    pam.loginLimits = [
      {
        domain = "@audio";
        type = "-";
        item = "rtprio";
        value = "95";
      }
      {
        domain = "@audio";
        type = "-";
        item = "memlock";
        value = "unlimited";
      }
      {
        domain = "@audio";
        type = "-";
        item = "nice";
        value = "-19";
      }
    ];
  };

  systemd = {
    services."user@".serviceConfig.LimitMEMLOCK = "infinity";
    user.settings.Manager.DefaultLimitMEMLOCK = "infinity";
  };

  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    pulse.enable = true;
    wireplumber.enable = true;

    extraConfig = {
      pipewire."10-settings" = {
        "context.properties" = {
          "support.dbus" = true;
          "mem.allow-mlock" = true;
          "mem.mlock-all" = true;
          "clock.power-of-two-quantum" = true;
          "cpu.zero.denormals" = true;
          "rlimit.nofile" = -1;

          "loop.rt-prio" = -1;
          "loop.class" = "data.rt";
          "context.num-data-loops" = -1;
          "context.data-loops" = [
            {
              "loop.rt-prio" = -1;
              "loop.class" = [
                "data.rt"
                "audio.rt"
              ];
              "library.name.system" = "support/libspa-support";
              "thread.name" = "data-loop.0";
            }
          ];

          "default.clock.rate" = rate;
          "default.clock.allowed-rates" = [ rate ];
          "default.clock.min-quantum" = 512;
          "default.clock.max-quantum" = 4096;
          "default.clock.quantum" = 1024;
          "default.clock.quantum-limit" = 16384;

          "module.rt.args" = rtArgs;
        };

        "context.properties.rules" = [
          {
            matches = [ { "cpu.vm.name" = "!null"; } ];
            actions.update-props."default.clock.min-quantum" = 4096;
          }
        ];
      };

      client."10-settings" = {
        "context.properties" = {
          "mem.warn-mlock" = false;
          "mem.allow-mlock" = true;
          # No "mem.mlock-all": this section is read by every PipeWire client
          # (KWin, the portal, recorders), and it pinned all of their memory,
          # over 3 GB in total. The pipewire and pipewire-pulse servers keep it.
          "log.level" = 0;
          "default.clock.quantum-limit" = 16384;
        };

        "filter.properties"."node.latency" = "1024/${toString rate}";

        "stream.properties" = streamProperties // {
          "node.latency" = "1024/${toString rate}";
        };

        "alsa.properties" = {
          "alsa.deny" = false;
          "alsa.access" = [
            "MMAP_INTERLEAVED"
            "MMAP_NONINTERLEAVED"
            "RW_INTERLEAVED"
            "RW_NONINTERLEAVED"
          ];
          "alsa.format" = [
            "FLOAT"
            "S32"
            "S24"
            "S24_3"
            "S16"
            "U8"
          ];
          "alsa.rate" = [
            44100
            48000
            88200
            96000
            176400
            192000
          ];
          "alsa.channels" = {
            min = 1;
            max = 64;
          };
          "alsa.period-bytes" = {
            min = 128;
            max = 2097152;
          };
          "alsa.buffer-bytes" = {
            min = 256;
            max = 4194304;
          };
          "alsa.volume-method" = "cubic";
        };
      };

      pipewire-pulse."10-settings" = {
        "context.properties" = {
          "mem.allow-mlock" = true;
          "mem.mlock-all" = true;
          "rlimit.nofile" = -1;
          "default.clock.quantum-limit" = 16384;
          "module.rt.args" = rtArgs;
        };

        "pulse.cmd" = [
          {
            cmd = "load-module";
            args = "module-switch-on-connect";
          }
        ];

        "stream.properties" = streamProperties;

        "pulse.properties" = {
          "server.dbus-name" = "org.pulseaudio.Server";
          "pulse.allow-module-loading" = true;
          "pulse.min.req" = "512/${toString rate}";
          "pulse.default.req" = "1024/${toString rate}";
          "pulse.min.frag" = "512/${toString rate}";
          "pulse.default.frag" = "1024/${toString rate}";
          "pulse.default.tlength" = "2048/${toString rate}";
          "pulse.min.quantum" = "512/${toString rate}";
          "pulse.idle.timeout" = 0;
          "pulse.default.format" = "F32";
          "pulse.default.position" = [
            "FL"
            "FR"
          ];
        };
      };
    };

    wireplumber.extraConfig."10-settings"."monitor.alsa.rules" = [
      {
        matches = [ { "node.name" = "~alsa_output.*analog.*"; } ];
        actions.update-props = {
          "audio.format" = "S32_LE";
          "audio.rate" = rate;
          "audio.allowed-rates" = [ rate ];
          "api.alsa.period-size" = 4096;
          "api.alsa.headroom" = 4096;
        };
      }
      {
        matches = [ { "node.name" = "~alsa_output.*hdmi.*"; } ];
        actions.update-props = {
          "audio.format" = "S32_LE";
          "audio.rate" = 48000;
          "audio.allowed-rates" = [ 48000 ];
          "api.alsa.period-size" = 1024;
          "api.alsa.headroom" = 1024;
        };
      }
    ];
  };
}

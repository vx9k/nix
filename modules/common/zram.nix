{ pkgs, ... }:

# zram swap without zram-generator, straight through the kernel sysfs interface
# (Documentation/admin-guide/blockdev/zram.rst). Pages are compressed with lz4
# on the way in; pages left idle are recompressed with zstd later.
let
  dev = "/sys/block/zram0";
in
{
  systemd = {
    services = {
      zram-swap = {
        description = "Compressed swap on /dev/zram0";
        wantedBy = [ "swap.target" ];
        before = [
          "swap.target"
          "shutdown.target"
        ];
        conflicts = [ "shutdown.target" ];
        unitConfig.DefaultDependencies = false;
        path = with pkgs; [
          gawk
          kmod
          util-linux
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        # Algorithms must be chosen before disksize initialises the device.
        script = ''
          modprobe zram
          echo lz4 > ${dev}/comp_algorithm
          echo "algo=zstd priority=1" > ${dev}/recomp_algorithm
          awk '/^MemTotal:/ { printf "%d", $2 * 1024 }' /proc/meminfo > ${dev}/disksize
          mkswap --label zram0 /dev/zram0
          swapon --priority 100 --discard /dev/zram0
        '';
        preStop = ''
          swapoff /dev/zram0
          echo 1 > ${dev}/reset
        '';
      };

      # Recompress pages marked idle on the previous run (untouched for an
      # hour), then mark everything idle for the next one.
      zram-recompress = {
        description = "Recompress idle zram pages with zstd";
        requisite = [ "zram-swap.service" ];
        after = [ "zram-swap.service" ];
        serviceConfig = {
          Type = "oneshot";
          Nice = 19;
          IOSchedulingClass = "idle";
        };
        script = ''
          echo "type=idle priority=1" > ${dev}/recompress
          echo all > ${dev}/idle
        '';
      };
    };

    timers.zram-recompress = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "1h";
        OnUnitActiveSec = "1h";
      };
    };
  };
}

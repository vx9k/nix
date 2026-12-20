# TLP with tlp-pd (power-profiles-daemon's D-Bus API, so `powerprofilesctl`
# and desktop toggles switch TLP's profiles). TLP loads upstream's
# defaults.conf first; only the differences from it are set here.
#
# Profiles: *_ON_AC is "performance", *_ON_BAT "balanced", *_ON_SAV
# "power-saver". With no battery TLP starts in performance, which is pushed
# to full throughput for this desktop (Ryzen 5 5600XT, RX 6500 XT, B550M).
# balanced and power-saver keep upstream's values.
let
  # Order matters: the per-disk lists below follow it.
  ssd = "ata-GIGABYTE_GP-GSTFS31480GNTD_SN195108918310"; # sdb
  hdd = "ata-WDC_WD10EZEX-75WN4A1_WD-WCC6Y3VSRS2Y"; # sda
in
{
  services = {
    # Plasma turns power-profiles-daemon on by default; tlp-pd provides the
    # same D-Bus API (Plasma's power profile switcher uses it) and the two
    # cannot run together.
    power-profiles-daemon.enable = false;

    tlp = {
      enable = true;
      pd.enable = true;

      settings = {
        # CPU: amd-pstate-epp. The performance governor also raises the floor
        # to the nominal clock, and EPP 0 makes boost ramp at once.
        CPU_DRIVER_OPMODE_ON_AC = "active";
        CPU_DRIVER_OPMODE_ON_BAT = "active";
        CPU_DRIVER_OPMODE_ON_SAV = "active";
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        # Upstream sets no governor; without these, leaving performance would
        # keep the performance governor, and EPP can't be changed under it.
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        CPU_SCALING_GOVERNOR_ON_SAV = "powersave";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        CPU_BOOST_ON_AC = 1;
        CPU_BOOST_ON_BAT = 1;
        CPU_BOOST_ON_SAV = 0;

        # GPU: pin amdgpu at its highest DPM clocks, so there is no ramp-up.
        RADEON_DPM_PERF_LEVEL_ON_AC = "high";

        # PCIe: ASPM off (the GPU's root port and HDMI audio had L1 on).
        PCIE_ASPM_ON_AC = "performance";
        # Runtime PM "on" (never suspend) for every device in performance,
        # amdgpu and xhci_hcd included, which upstream leaves alone.
        RUNTIME_PM_DRIVER_DENYLIST = "";

        # SATA: no link power management, and the HDD never spins down.
        SATA_LINKPWR_ON_AC = "max_performance";
        DISK_DEVICES = "${ssd} ${hdd}";
        DISK_SPINDOWN_TIMEOUT_ON_AC = "keep 0";
        DISK_IOSCHED = "adios adios";

        # 0 leaves vm.dirty_writeback/expire_centisecs to the sysctls in
        # kernel.nix; upstream's 15/60 s would overwrite them.
        MAX_LOST_WORK_SECS_ON_AC = 0;
        MAX_LOST_WORK_SECS_ON_BAT = 0;

        # Audio: no codec or controller power-down (no pops, no wake-up delay).
        SOUND_POWER_SAVE_ON_AC = 0;
        SOUND_POWER_SAVE_CONTROLLER = "N";

        # USB: TLP leaves USB power alone. The udev rule below keeps it awake.
        USB_AUTOSUSPEND = 0;
      };
    };

    # USB_AUTOSUSPEND=0 only stops TLP from managing USB, so the root hubs and
    # the Bluetooth radio stayed on the kernel's "auto". Force every USB
    # device, hubs included, to "on" when it appears.
    udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", TEST=="power/control", ATTR{power/control}="on"
    '';
  };
}

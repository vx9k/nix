{ pkgs, ... }:

{
  boot = {
    # CachyOS with the BORE scheduler (+ sched_ext), GCC, generic x86-64.
    # Chaotic's plain linuxPackages_cachyos is EEVDF (no CONFIG_SCHED_BORE)
    # and Clang ThinLTO; with Clang, the out-of-tree bcachefs module (Rust +
    # C) fails at module BTF generation, while this GCC build compiles it
    # unmodified. Chaotic only caches generic and Zen 4 builds, and Zen 4
    # won't run on Zen 3.
    kernelPackages = pkgs.linuxPackages_cachyos-bore;

    consoleLogLevel = 0;

    kernelModules = [ "tcp_bbr" ];

    kernelParams = [
      "quiet"
      "splash"
      # CachyOS builds overlayfs with CONFIG_OVERLAY_FS_INDEX=y; the stock
      # NixOS kernel leaves it off. With the index on, the kernel refuses a
      # second overlay on the same upperdir, which is how switching the /etc
      # overlay works, and activation then unmounts /etc without a
      # replacement.
      "overlay.index=0"
      "accept_memory=eager"
      "amd_iommu=pgtbl_v2"
      "amd_pstate=active"
      "delayacct"
      "enable_mtrr_cleanup"
      "gbpages"
      "hardened_usercopy=on"
      "hash_pointers=always"
      "hibernate=no"
      "nohibernate"
      "init_on_alloc=1"
      "init_on_free=1"
      "int_pln_enable"
      "iomem=strict"
      "iommu.forcedac=1"
      "iommu.strict=1"
      "iommu.passthrough=0"
      "ipcmni_extend"
      "nmi_watchdog=0"
      "nowatchdog"
      "page_alloc.shuffle=1"
      "pci=pcie_bus_perf,realloc"
      "pcie_ports=native"
      "preempt=full"
      "psi=1"
      "randomize_kstack_offset=1"
      "reboot=cold,efi"
      "skew_tick=1"
      "slab_nomerge"
      "threadirqs"
      "transparent_hugepage=always"
      "transparent_hugepage_shmem=within_size"
      "transparent_hugepage_tmpfs=within_size"
      "vsyscall=none"
      "workqueue.power_efficient=0"
    ];

    kernel.sysctl = {
      "net.core.netdev_budget" = 1024;
      "net.core.netdev_budget_usecs" = 8000;
      "net.core.dev_weight" = 128;
      "net.core.netdev_max_backlog" = 32768;
      "net.core.somaxconn" = 8192;

      "net.core.rmem_max" = 33554432;
      "net.core.wmem_max" = 33554432;
      "net.core.rmem_default" = 1048576;
      "net.core.wmem_default" = 1048576;
      "net.core.optmem_max" = 65536;
      "net.ipv4.tcp_rmem" = "4096 1048576 33554432";
      "net.ipv4.tcp_wmem" = "4096 65536 33554432";
      "net.ipv4.udp_rmem_min" = 16384;
      "net.ipv4.udp_wmem_min" = 16384;

      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.ipv4.tcp_fastopen" = 3;
      "net.ipv4.tcp_mtu_probing" = 1;
      "net.ipv4.tcp_notsent_lowat" = 16384;
      "net.ipv4.tcp_slow_start_after_idle" = 0;
      "net.ipv4.tcp_tw_reuse" = 1;

      "vm.max_map_count" = 2147483647;
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.watermark_scale_factor" = 150;
      "vm.vfs_cache_pressure" = 25;
      "vm.dirty_background_bytes" = 268435456;
      "vm.dirty_bytes" = 536870912;
      "vm.dirty_expire_centisecs" = 3000;
      "vm.dirty_writeback_centisecs" = 500;
      "vm.compaction_proactiveness" = 0;
      "vm.extfrag_threshold" = 700;
      "vm.zone_reclaim_mode" = 0;
      "vm.stat_interval" = 10;

      "fs.inotify.max_user_instances" = 8192;
      "fs.inotify.max_queued_events" = 32768;
      "fs.suid_dumpable" = 0;
      "fs.protected_fifos" = 2;
      "fs.protected_regular" = 2;
      "fs.protected_symlinks" = 1;
      "fs.protected_hardlinks" = 1;

      "kernel.nmi_watchdog" = 0;
      "kernel.kptr_restrict" = 2;
      "kernel.dmesg_restrict" = 1;
      "kernel.yama.ptrace_scope" = 1;
      "kernel.unprivileged_bpf_disabled" = 1;
      "net.core.bpf_jit_harden" = 2;
      "kernel.kexec_load_disabled" = 1;
      "kernel.sysrq" = 0;
      "vm.mmap_rnd_bits" = 32;
      "vm.mmap_rnd_compat_bits" = 16;

      "net.ipv4.tcp_syncookies" = 1;
      "net.ipv4.tcp_rfc1337" = 1;
      "net.ipv4.conf.all.rp_filter" = 1;
      "net.ipv4.conf.default.rp_filter" = 1;
      "net.ipv4.conf.all.accept_redirects" = 0;
      "net.ipv4.conf.default.accept_redirects" = 0;
      "net.ipv4.conf.all.secure_redirects" = 0;
      "net.ipv4.conf.default.secure_redirects" = 0;
      "net.ipv4.conf.all.send_redirects" = 0;
      "net.ipv4.conf.default.send_redirects" = 0;
      "net.ipv4.conf.all.accept_source_route" = 0;
      "net.ipv4.conf.default.accept_source_route" = 0;
      "net.ipv6.conf.all.accept_redirects" = 0;
      "net.ipv6.conf.default.accept_redirects" = 0;
      "net.ipv6.conf.all.accept_source_route" = 0;
      "net.ipv6.conf.default.accept_source_route" = 0;
      "net.ipv4.icmp_echo_ignore_broadcasts" = 1;
    };
  };
}

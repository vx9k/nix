{
  security = {
    audit = {
      enable = true;
      backlogLimit = 65535;
      failureMode = "printk";
    };

    auditd = {
      enable = true;
      settings = {
        log_format = "ENRICHED";
        max_log_file = 50;
        num_logs = 10;
        max_log_file_action = "rotate";
      };
    };
  };

  systemd.sockets.systemd-journald-audit.enable = false;
}

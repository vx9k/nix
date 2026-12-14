{
  networking = {
    hostName = "desktop";
    useNetworkd = true;
    useDHCP = false;

    firewall = {
      enable = true;
      backend = "nftables";
    };

    nftables = {
      enable = true;
      flushRuleset = false;
    };
  };

  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    networks."10-ethernet" = {
      matchConfig.Type = "ether";
      networkConfig = {
        DHCP = "yes";
        IPv6AcceptRA = true;
        IPv6PrivacyExtensions = "yes";
      };
      dhcpV4Config.UseDNS = false;
      dhcpV6Config.UseDNS = false;
      ipv6AcceptRAConfig.UseDNS = false;
    };
  };
}

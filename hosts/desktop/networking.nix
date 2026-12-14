{
  networking = {
    hostName = "desktop";
    useNetworkd = true;
    useDHCP = true;
    tempAddresses = "enabled";

    firewall = {
      enable = true;
      backend = "nftables";
    };

    nftables = {
      enable = true;
      flushRuleset = false;
    };
  };
}

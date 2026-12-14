let
  cloudflareDns = [
    "1.1.1.1#cloudflare-dns.com"
    "1.0.0.1#cloudflare-dns.com"
    "2606:4700:4700::1111#cloudflare-dns.com"
    "2606:4700:4700::1001#cloudflare-dns.com"
  ];
in
{
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = cloudflareDns;
      FallbackDNS = [ ];
      Domains = [ "~." ];
      DNSSEC = true;
      DNSOverTLS = true;
      LLMNR = false;
      MulticastDNS = false;
    };
  };

  services.timesyncd = {
    enable = true;
    servers = [
      "time.cloudflare.com"
      "162.159.200.1"
      "162.159.200.123"
    ];
    fallbackServers = [ ];
  };
}

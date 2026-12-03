{
  config,
  lib,
  host,
  ...
}:

{
  networking = {
    hostName = host;
    useNetworkd = lib.mkDefault true;
    nftables.enable = true;
    stevenblack.enable = true;
    firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];

    nameservers = [
      "9.9.9.9#dns.quad9.net"
      "149.112.112.112#dns.quad9.net"
      "2620:fe::fe#dns.quad9.net"
      "2620:fe::9#dns.quad9.net"
    ];
  };

  services = {
    resolved = {
      enable = true;

      settings.Resolve = {
        DNSOverTLS = "opportunistic";
      };
    };

    openssh = {
      enable = true;

      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    tailscale = {
      enable = true;
      openFirewall = true;
    };
  };

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];
}

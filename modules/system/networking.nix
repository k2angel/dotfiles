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
    nameservers = [ "127.0.0.1" ];
    nftables.enable = true;
    stevenblack.enable = true;
    firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];
  };

  services = {
    resolved.enable = true;

    coredns = {
      enable = true;

      config = ''
        . {
          bind 127.0.0.1
          hosts {
            reload 0
            fallthrough
          }
          forward . tls://9.9.9.9 tls://149.112.112.112 {
            tls_servername dns.quad9.net
          }
        }
      '';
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

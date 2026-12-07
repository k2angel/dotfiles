{
  pkgs,
  username,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
  ];

  nix = {
    distributedBuilds = true;

    settings = {
      substituters = [
        "http://visterhv.local:5000"
      ];

      trusted-public-keys = [
        "visterhv.local-1:KqgJoa8u0ohKFtOf6QxI9z27e0ubRNlXtVdi0UJ0uuo="
      ];
    };

    buildMachines = [
      {
        hostName = "builder";
        system = pkgs.stdenv.hostPlatform.system;
        protocol = "ssh-ng";
        maxJobs = 3;

        supportedFeatures = [
          "nixos-test"
          "benchmark"
          "big-parallel"
          "kvm"
        ];
      }
    ];
  };

  services.xserver.videoDrivers = [ "modesetting" ];

  features = {
    bluetooth.enable = true;
    wireless.enable = true;
  };

  hardware.graphics = {
    enable = true;

    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  networking = {
    useDHCP = false;
    useNetworkd = false;
    wireless.iwd.enable = true;
    firewall.allowedUDPPorts = [ 5353 ];
  };

  systemd.network = {
    enable = true;

    networks."25-wireless" = {
      name = "wlan0";
      dhcpV4Config.UseDNS = false;

      networkConfig = {
        DHCP = true;
        MulticastDNS = true;
      };
    };
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };

  users.users.${username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINR2QeX5/nYQeKgtB7uzU6v2TUcrUXEUQE0PvuayzGV9 k2angel@visterhv"
  ];
}

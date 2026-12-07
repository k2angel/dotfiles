{
  pkgs,
  username,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./disk-config.nix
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

  features = {
    wireless.enable = true;
  };

  services.xserver.videoDrivers = [ "modesetting" ];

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
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAotydZPSq8NaJ4K9JXhI9MFf0sA8wZABv2hoCarq1RxnQYH4928moHX7B40K5gO3Bo99eAdae+219jMlzREfn0buCPuik55IeutN0mT803F6RuAYNF7ppBPNLhLD6UN4bfLV00MbnkKqj2fqDsCJv7X6NGHwnX9qmP4zRI6afphP2WQhW4GfGSLDcuCkVqcRcEeAYBN8HfT8bMp+NQ/vVKKGb4YNB8qZlpdKnmGFDNc+ugpExzGAGSAD3to6SQ5BoHTit4wFA2ZoL1qVds3h3YhzMT1DgaVYd4dKSmjiz/p/oTsVq7KyYQ2cBsoT4niWdQmD+jy7jNklsNyymB6pie8BonRQtywCAwo+vXhhGA40vwjaTwIlf0tfWknaKWhshPuwqEvaL1TQqiYCaYe3wFMGbBGjMsApR0Bv8mmwcssjFRJLOmpalb0Bjmf56cUBWPbqICqlzBcIsr6i+aFMUuQYkQCQpYDYunYrrOsoIsihHg2ic2bcieQeh56DpNCB8r7kHePnxO7F6ClwK9T8QsHSflm0L9WycfsVtn/HhBEbhx6qZ0Ezpi15fB9u47M+8WJB/c87Q80aCwKol47CiahfZIYk1iaE8eOjHNVruhaHbYq8G3WlVC0F7dovL+UZo2k/sx1xUWrD9soaPMO58c9t737OZVWvRwr8Vn6ypub7DcH1gPS8p5VO88iWTCNtK5QvGcEnlG1RSbwdzImazEtWzNjKuSOXaUVoWkMrwsqKy4F726bbTZuz9iF1QchTn/rKXj8fDLbtYJHMX105/QwD1LWdykf/HDBAAEF83L56yaxq9dfQxz2CkeI3ckoK4/sG6312ccGaSQcyy29TJEz74R81QWmjJlc/I+lWvVExRpVTSZ7NRLZS1Tu2R+wRd4zJtnN9U8n7DOM4MnYTZelYfpbkWD5t0B5oQIyeU3JHN29M8CiicpanXSN5w/SSU11XWmE9oIWSZLRYwOSZerNfRAsohhbFN4JEO++544NuyEewrKAXb67s5AxPp3jeq3dy5SIIEN2rNqXdfvw8gaesFIsCCq4+Bd7LWunp3Vv3uTU2nrEIdlsAmYKHXArnHHRvFQeFhu5FHIHB64Vcl09xp4NDCuHlEABjoS85H/HtZ6RfrWlU4HmBxHSNlmqqcRGj2A6jVSlPYrqu088KRvztbIs9A6mrdDkrX7nN/taEHKBXmzyLA75EL7t1uhZBtTTfbbsfJfsYeP+WXbxhBbSyoxctFqsbT9dQAc3BPR1RuDgwF/PsBvTNY4+PmVQmi5cGZT6XOef6F/x+CRme+QmAl+xrZOVvuwVspbzmP5dtbQSpUCj5UB9sv47r2QpElASmpKoqJXrcoLGsfpCVPGEroA1mV2B4t/EuQM1EjuP8pir57ztFK2jo7eUyIzB9DfI734zJC15DAGHCpfke00S1n43StOJS1JoUoyhUreRo3oyyzkkJ9MwIzLsLhd62L7VoC8nlqpCWNeOqLjpnBpZSMjtCJU/pS+YL+bjSim4CKsC8mMpyJnQVyhw75KyUiWkbQAs3atin6yzuF9PdIf+4UvJEcOZSlHY/4bhpWU10fI0M5lowjE/RAJczdF3+nUETMhv+UIkexmtkmQ+TaJ9yCR7fHt3A4Fpb/pQ/itjMC4+kyQmpQNM0jVzp7pBo7+Id7EhTq9Xmp5N7karu1zw9MoZXis7TYKS68tchVczEQ3ccJU+Ea6Y3/PM7wJpwFFJTWnQ5I5oSngqOMI7xjfdEodzK4J2xFBUF86mhEbXp1uSqWrDsXizh9s1PsGuZU k2angel@visterhv"
  ];
}

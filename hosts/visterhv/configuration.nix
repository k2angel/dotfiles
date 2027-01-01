{
  pkgs,
  username,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./networking.nix
    ./virtualisation.nix
  ];

  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    substituters = [
      "https://nix-community.cachix.org"
      "https://cache.nixos-cuda.org"
    ];

    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];

    trusted-users = [
      "nixremote"
      "@wheel"
    ];
  };

  features = {
    lanzaboote.enable = true;
    razer.enable = true;
  };

  fileSystems =
    let
      btrfsOption = [
        "noatime"
        "compress=zstd"
      ];
    in
    {
      "/".options = btrfsOption;
      "/home".options = btrfsOption;
      "/nix".options = btrfsOption;
      "/.swap".options = [
        "noatime"
        "nodatacow"
      ];
    };

  swapDevices = [
    {
      device = "/.swap/swapfile";
      size = 32 * 1024;
    }
  ];

  services.xserver.videoDrivers = [ "nvidia" ];
  programs.uwsm.waylandCompositors.sway.extraArgs = [ "--unsupported-gpu" ];

  hardware = {
    graphics.enable = true;

    display = {
      edid = {
        packages = [
          (pkgs.runCommand "lg-edid" { } ''
            mkdir -p $out/lib/firmware/edid
            cp "${./edid/lg.bin}" $out/lib/firmware/edid/lg.bin
          '')
        ];
      };

      outputs = {
        "DP-2".edid = "lg.bin";
      };
    };

    nvidia = {
      open = true;
      powerManagement.enable = true;
    };

    openrazer = {
      enable = true;
      users = [ username ];
    };
  };

  programs = {
    gamemode.enable = true;

    java = {
      enable = true;
      package = pkgs.jdk.override { enableJavaFX = true; };
    };

    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        pipewire
        pipewire.jack
        jportaudio
        ffmpeg
      ];
    };

    steam = {
      enable = true;
      protontricks.enable = true;

      extraCompatPackages = with pkgs; [
        proton-ge-bin
        proton-rtsp-bin
      ];
    };
  };

  services = {
    hardware.openrgb.enable = true;
  };

  users.users = {
    ${username} = {
      uid = 1000;
      openssh.authorizedKeys.keys = [
        "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAYpEUz3bwL36jAwtyLPbT0KH5CeWFSZ9Kjt0zLECM0L3X68u3LugxWZaOiPQmQsEJMYY3+5mZZLwo4h4fl2IP+ScmBdCvq0rd9Nr44aAHOB7DorOic4dXeI3sglFwVL1z0Nao7f2C1IeUglRG+pHeJJXggVo9zTvohnPaanIELY8ueZACGTSA1WVHuA59m70dAkIsqQ4DDd+WXRiEPCdGW4aUVIeCcDtHn1gy7XnXjbiWZGsuGOhVrpWWIvUjxnXuvnNrIqt+BcZbMnwEKfFOiw0bWIDBEV6BEaFYRJzxvu7DJeGXqP+KM8N6FB0m0tfHNNhzEOQg0S1OzAHQh+k8B/EVgjAa6of6rW3dunnCpKW5rlT1alniylMspzw3G2kIyO7/hgCJOD/yiFMph2PvFtw6kgccAkTa/xwPP22E/PLhMlTx5Xq6xAm/ACtK/OiQQKqEO+ODnkTLp67HEdjzGes/HkZ//zyttzrbiMi7KQ4f9zCvWIxsVisV6iDLaiq4/p0SgKalf39z2tV4tuebFTAZUv/0Gl+5sNrxnTMG9OJRaLPxxpzqu326Nx7qobeyUam7o++6Y1RBKS9G4w2oASNHCXyexjLAlA1o1IQw4ysgBEKkYjuv70++y/NLLSWuRiDvfxL+ys+ezPtMF3m3oKLUAKgwPKcBRbmoMGFTmADrpcbABmFkJWIxg7HkfBiBMdWNVZRR251ex5fScERhjJLw0rwSoNgBN7vIx57Tpq5YeV9rICS9x8aq00Q1ICqR4K1tTI0q+o8Ns+WSzshY2LLwPuw2gvr1LgSeAbfjQCmxVoWmhLCzTLH9iNg1BeflZmKqRX+hmdBsQfapx8l0gSZt6cGlD5RVvSVflRP5WtIHEfMW52CibG32DSLtUlDO2cP5Kd497zl7XtvicugYZ1KRgSGjFmixXDjobiZrxUO/DZWKuLF+SY+ape1j1uYk2qcPCfLo0pf0oCH/UNXeM5NxaUqShAZSVKdeqCH8O9iFBmHbK7W0Z6s4MbdifC9vnZswrKgyi5XsbCi4nXSaFYeRngFUqdHHyeaq5GiTO4u+MRKVbgzkPDq3F6kNdklH1Y3wd9uHjaI+nAjt60krb63XK79Iz0tU8Scxx77JT2BLNvwd/L7BHwclbh01SLzmrIJyWZfyyQRfXICnriTYATwq/aAfVZpXEAnOy7SFNuEft0vlTgGnwh0eZQGnnG+9kkWNlZWas2iJd7XEw1LNPwH618viZqbI57bgDdVMaiZQXAvBFjREkLMSqWJ+vo9y+PzsRdixqVl/64jyQ3njczTmHYSdPeQ8JjtkEiY6pJJ8BwxVoTt27/EQ0Jrx28ZI8HKVXyyM+WQ4haaShw8Zs+mGKap7ltNVj0D+x66pTuChhLziE3xCMfPXtG1H9u4Q23Bi+Uc10+saaulwcydYlXn2Gp2tNldcGLyVW/DpBb8FRgvOHnk5n46bUQu81aRN8+DEcTCigHT6p5KkdpvyMa7n2t+Mt4IzIIA2S+6JyivippAUi4rCeBZQCuGpEohvu/xR1WLQAQe2UCh9AGph3aOnAWoaz1llA1mvxSeatpzGYqqV/BRF9M2BNj8TpDPUjQqfuL6Z6lO28agCgQxa/+rk8czd4mGSY847WnkwcGpz4+U8jEbW8J+taZCSoahC6Wgs7pA++Gn+xScZEno4HdnvgRpKKjpVqwmGiEaw4zEXVMB1AQkeqs7W9Xz0EMoUc7UQBvfXoMeivcZE416dO2ixEKnm2VVezuAFn2oNyHhB/kotYuvstslGdAwx94jB u0_a468@localhost"
      ];
    };

    nixremote = {
      isSystemUser = true;
      group = "nixremote";

      openssh.authorizedKeys.keys = [
        "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA8pgrI8+EHgCGj9zwSITRMpqlG7CfM+5t5Ca1JRigm7lC53ByFUKMYxFweBxrcuEXHvyaULL5N0Ddf62W9PoOn+krH2At+Xf4p2bv5Ni3fewXB2a+O+uQGv9zs1pHMVKUBG2fV20PviAS0PoKlrbShbJaKe1SLw9yKGZWChgxqt1K6ajanVkCWUskDQf6F9Ju9RYuIzLQy38bq72mHw57PcKPat1OKWLnK8D32WG13g5kKJ8wFT453tQ6hWg9SWG+VYYz0HtmO6TN52beLkg0u2FN9w7Ra2AWJRo+BhChAHN3s/KI77eebQqlcuC7y2kONYhbQJ7l2OHtegUqMoeDJj62p1EkzHwvT9fCXA5u7tEKSKjRZ/onZLqfknTW4XwIsF1FjzZBmXVW08To2ECAWnbuR/2NZFVGucu8ts8nUv1Jx76+rXAdACdr4OVfwPtQeDG5joblXv4cKtaYaJW/jzxqN+uLpLyGThPMBmnTfY3LtZt7MYfo3lgIzJK0RAS7NpAADRNI/GQREsVR5GAS5PEE84FsBtTtLtLh9LFRA+hkPUzMPmaKRMUMeCp7SILij3HRbzNTofdU42IdCpOOXiOOsveu7gZjOpGeE2g0D9mTzszKnf6lNpsyQ9VHL/AQN3r3s5++6UIyoukuQmeS6Adyr+KGGba0jBgTP54fYqvErvfltWKoMXfMO+JS85D0tztmB2R8L1pnp+ShcE3ZYdSwVWVHHqe5Cu/ouNDzshRuh7zcsq8HZElo+N2RCqwBOM6nNZ2SrwDhP7go+AsmeO0AZJffGHayRanSiJEpqHMGvTGT/L+VAsQgkbPLoAdpgvJZ2lFhSv2A68h8b9hpsk8NFJDbDoMTztd6tFvGS/b22pHYc/RNgDL/lodbTgB7Y7eOk1zyANY55TG3V8/5n/LmIoruVMIz0s8kpU7dBTpi98bEr/vDKaRLNoC71xM0Gug2bhYkKQSP3T/ek5tLaNymMjdupq6HwQSG1jzC2c4+jzQp8kJROzGs4asBVIW9aRWrEatZzPb8vWhCc1W8tXhNN5bCkVd1QTKB/QDb1m2aKY/1hcMQbq16HLyMadpjFHbiOlfE5YsH8RVMox1tqzK4FBSsbnQONUhBCkwE1a46LrSCJVKu+kULHcqyrQO2O4i+qZY5EoOiIz/pfQEwT17B2SVFMC3M9JmUt9OTzKL/kG4keqBzaWqbs0+Bh8t/vv0JwjbzHeUNy7wfcglcJDxBTWLrYRnRAG0LvAofDoSDkKAp1hdWE8QZb7fnEbyysZTcZDNnqFyVdgzFaj7wi+S1R/FB3jOLvFgVHCdciId5zT2lcUlaT/+wTfRqiUpT6MGef6QiI1bACtc163Q9GSanlmTQXPJQfaURRbK/HKVUoLeqom67cd3iFCZaWJB66t100oKE7UgMZVahDdPyIeuqFX/AEV+tD24CNipxSNzVGGb16wm42m69k/YYHb+JUvFCvNKt2H/yzXD+xMn1kgZsuM2jozyA+xAPZsXGZJJ/9UoQpyJfQWQ3ZjHPpZ4acR+cLPSbTx8FWlNz2okoWUd6RjWvwRSGv15vb2MsL9uCtT0ZF59br4gveDHwWLg8+X9SKqEVwzwGcCdrS8O2tQgi/7GG+CraMvhLA+W6flqT7pJCwTn2WX4hdQgCBF8Vm1N/qt0lObfKt4vFwMhmVmSj2t5DxkUWCWM1dTUqAeULAhRqQr1u9n6B9jHrPCOslUIZHyj0T3retFxzyUTgPylpU1bWU3OGsIvLYnWcsP3gvOcrSoZh7LXr+jDiwjzs root@yoga-310"
      ];
    };
  };

  users.groups = {
    nixremote = { };
  };

  environment.systemPackages = with pkgs; [
    ffmpeg
    llama-cpp-cuda
    python3
    umu-launcher
    wineWow64Packages.waylandFull
    winetricks

    (pkgs.writeShellScriptBin "wine64" ''
      exec ${pkgs.wineWow64Packages.waylandFull}/bin/wine "$@"
    '')
  ];

  environment.variables = {
    PROTONPATH = pkgs.proton-ge-bin.steamcompattool.outPath;
  };
}

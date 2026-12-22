inputs: {
  mkNixosConfig =
    args@{
      host,
      username,
      ...
    }:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = args;

      modules = [
        inputs.nixpkgs-xr.nixosModules.nixpkgs-xr
        inputs.disko.nixosModules.disko
        inputs.lanzaboote.nixosModules.lanzaboote
        inputs.home-manager.nixosModules.home-manager
        inputs.stylix.nixosModules.stylix
        ../hosts/${host}/configuration.nix
        ../modules/system
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "bak";
            extraSpecialArgs = args // {
              isNixOS = true;
            };

            users.${username} = {
              imports = [
                ../hosts/${host}/home.nix
                ../modules/home
              ];
            };
          };
        }
      ];
    };

  mkHomeConfig =
    args@{ host, ... }:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = inputs.nixpkgs.legacyPackages.${builtins.currentSystem};
      backupFileExtension = "bak";
      extraSpecialArgs = args // {
        isNixOS = false;
      };

      modules = [
        inputs.stylix.homeModules.stylix
        ../hosts/${host}/home.nix
        ../modules/home-manager
      ];
    };
}

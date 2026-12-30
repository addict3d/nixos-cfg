{
  description = "Yokan [desktop] NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    #musnix.url = "github:musnix/musnix";
    #musnix.inputs.nixpkgs.follows = "nixpkgs";

    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    # neovim-nightly-overlay.inputs.nixpkgs.follows = "nixpkgs-unstable";
  };

  outputs =
    inputs:

    rec {
      # nixosModules = import ./nixos/modules;
      formatter.x86_64-linux = inputs.nixpkgs.legacyPackages.x86_64-linux.nixfmt;

      nixosConfigurations = {
        Yokan =
          inputs.nixpkgs.lib.nixosSystem

            rec {
              system = "x86_64-linux";
              modules = [
                #inputs.musnix.nixosModules.musnix
                ./configuration.nix # Configuration file from regular /etc/nixos config

                ./home.nix # despite the name, a system module (lorri); see CLEANUP.md

                inputs.determinate.nixosModules.default
              ];
              specialArgs = { inherit inputs; }; # Inherit inputs to configuration.nix so you can call inputs.inputname
            };
      };

      # User layer: standalone Home Manager, applied with
      #   home-manager switch -b bak --flake '.#nick@Yokan'
      homeConfigurations."nick@Yokan" = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = import inputs.nixpkgs {
          system = "x86_64-linux";
          config.allowUnfree = true; # replaces what useGlobalPkgs carried over
        };
        extraSpecialArgs = { inherit inputs; };
        modules = [ ./nick-home.nix ];
      };
    };
}

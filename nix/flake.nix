{
  description = "NixOS & Home Manager configuration of justin";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
    private.url = "git+ssh://git@github.com/jfortunato/dotfiles-private";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, multiverse, home-manager, ... }@inputs:
    let
      # Use the multiverse (https://nixmultiverse.com/docs/) flake to access every package version that exists in nixpkgs history. This can be used to
      # install older versions of packages, or we can access the newest nixos-unstable packages by referencing `multiverse.tip`
      mkMultiverse = system: multiverse.lib.mkMultiverse {
        inherit system;
        config = {
          allowUnfree = true;
          permittedInsecurePackages = [ "keeweb-1.18.7" ];
        };
      };

      mkNixosConfig = { hostname, system }: nixpkgs.lib.nixosSystem rec {
        specialArgs = { inherit inputs; multiverse = mkMultiverse system; };
        modules = [
          ./hosts/${hostname}
          # Home Manager as a module configuration. When using Home Manager on a NixOS system,
          # we can apply these configurations with `sudo nixos-rebuild switch --flake .#hostname`.
          home-manager.nixosModules.default {
            home-manager.extraSpecialArgs = specialArgs;
            home-manager.users."justin" = import ./hosts/${hostname}/home.nix;
          }
        ];
      };

      mkHomeConfig = { path, system }: home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${system};
        modules = [ path { non-nixos.enable = true; } ];
        extraSpecialArgs = { inherit inputs; multiverse = mkMultiverse system; };
      };
    in
    {
      nixosConfigurations = {
        ct14-a4 = mkNixosConfig { hostname = "ct14-a4"; system = "x86_64-linux"; };
        nixos-x1c6 = mkNixosConfig { hostname = "nixos-x1c6"; system = "x86_64-linux"; };
      };

      # Standalone Home Manager configuration. When using Home Manager on a non-NixOS system,
      # we can apply these configurations with `home-manager switch --flake .#default`.
      # If any host needs special configuration, it can have it's own home.nix file and
      # we can apply it with `home-manager switch --flake .#hostname`.
      homeConfigurations = {
        # Don't need to specify a custom home.nix for default.
        default = mkHomeConfig { path = ./modules/home-manager/home.nix; system = "x86_64-linux"; };
        "justin@justin-arch" = mkHomeConfig { path = ./hosts/non-nixos/justin-arch/home.nix; system = "x86_64-linux"; };
      };
    };
}

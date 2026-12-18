{
  description = "NixOS & Home Manager configuration of justin";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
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
        };
      };
    in
    {
      # Standalone Home Manager configuration. When using Home Manager on a non-NixOS system,
      # we can apply these configurations with `home-manager switch --flake .#default`.
      homeConfigurations = {
        default = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs; multiverse = mkMultiverse "x86_64-linux"; };
          modules = [
            ./nix/modules/home-manager/home.nix
            { non-nixos.enable = true; }
          ];
        };
      };

      homeManagerModules.default = ./nix/modules/home-manager/home.nix;
    };
}

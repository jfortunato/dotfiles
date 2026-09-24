{ inputs, ... }:

{
  imports = [
    inputs.private.homeManagerModules.default
    ../../../modules/home-manager/home.nix
  ];
}

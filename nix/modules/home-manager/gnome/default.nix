{config, pkgs, lib, ...}: {
  imports = [
    ./dconf.nix
  ];

  options = {
    gnome.enable = lib.mkOption {
      type = lib.types.bool;
      default = pkgs.stdenv.hostPlatform.isLinux;
      description = "Whether to enable GNOME configuration";
    };
  };

  config = lib.mkIf config.gnome.enable {
    home.packages = with pkgs; [
      file-roller
      gnomeExtensions.appindicator
    ];
  };
}

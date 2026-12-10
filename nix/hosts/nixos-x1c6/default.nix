# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, inputs, lib, pkgs, ... }:

{
  imports =
    [
      inputs.private.nixosModules.default
      inputs.disko.nixosModules.disko
      ./disk-config.nix
      # Common system configuration.
      ../../modules/nixos/system.nix
      # Common intel laptop configuration.
      ../../modules/nixos/intel-laptop-ssd.nix
      # Configs from nixos-hardware.
      inputs.nixos-hardware.nixosModules.lenovo-thinkpad-x1-6th-gen

      # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # Hide the boot menu. Hold down space during boot to show it.
  boot.loader.timeout = 0;
  boot.zfs.forceImportRoot = false;

  networking.hostName = "nixos-x1c6";
  networking.hostId = "007f0200";

  services.zfs.autoScrub.enable = true;
  services.fwupd.enable = true;

  # Preserve battery health: start charging below 75%, stop at 80%.
  # The end threshold is set first because the kernel rejects a start threshold >= the current end.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="BAT0", \
      ATTR{charge_control_end_threshold}="80", \
      ATTR{charge_control_start_threshold}="75"
  '';

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "battery-fullcharge" ''
      echo 100 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold >/dev/null
      echo 0   | sudo tee /sys/class/power_supply/BAT0/charge_control_start_threshold >/dev/null
      echo "Charging to 100% until reboot (run battery-limit to restore 75-80%)."
    '')
    (pkgs.writeShellScriptBin "battery-limit" ''
      sudo udevadm trigger -s power_supply -c add
      cat /sys/class/power_supply/BAT0/charge_control_{start,end}_threshold
    '')
  ];

  # Use zram for swap. ZFS does not support swap files, and the recommended alternative is
  # usually to use a different filesystem on a separate swap partition. Since I want to simplify
  # encryption by using native ZFS encryption for everything, using zram is a decent alternative.
  zramSwap.enable = true;

  programs.steam.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?

}

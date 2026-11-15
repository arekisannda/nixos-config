{ sshAuthorizedKeys, ... }:

{
  pkgs,
  lib,
  modulesPath,
  nixpkgs-unstable,
  ...
}:

{
  build.lastModified = 1794692211;

  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
  ];

  boot.kernelModules = [ "zfs" ];
  boot.kernelParams = [ "copytoram" ];
  boot.kernelPackages = pkgs.linuxPackages;
  boot.supportedFilesystems = lib.mkForce [
    "btrfs"
    "reiserfs"
    "vfat"
    "f2fs"
    "xfs"
    "ntfs"
    "cifs"
    "zfs"
  ];

  systemd.services.sshd.wantedBy = pkgs.lib.mkForce [ "multi-user.target" ];
  users.users.root.openssh.authorizedKeys.keys = sshAuthorizedKeys;

  services.fwupd.enable = true;
  services.fwupd.package = nixpkgs-unstable.fwupd;

  environment.systemPackages = with pkgs; [
    dmidecode
    ethtool
    hdparm
    lm_sensors
    mokutil
    neovim
    nvme-cli
    pciutils
    smartmontools
    stress-ng
    tmux
    usbutils
  ];
  boot.zfs.forceImportRoot = false;
}

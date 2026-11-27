{ ... }:

{
  # configure ZFS + Borg bakcups
  boot.kernelModules = [ "zfs" ];
  boot.supportedFilesystems.zfs = true;
  boot.zfs = {
    extraPools = [ "backup" ];
    forceImportRoot = false;
  };

  # set hostId for ZFS
  networking.hostId = "4e98920d";

  services.zfs.autoScrub = {
    enable = true;
    interval = "monthly";
    pools = [ "backup" ];
  };

  services.smartd.enable = true;

  services.zfs.zed.settings = {
    ZED_NOTIFY_VERBOSE = true;
  };

  services.borgbackup.repos.fw13 = {
    path = "/srv/borg/remote/fw13";
    authorizedKeys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE4PjggF7VpYS/E/5a1DO+gdlP9Tmac0UbUC+CujA0st"
    ];
    quota = "300G";
  };

  # maintain ZFS snapshots
  services.sanoid = {
    enable = true;

    datasets."backup/borg" = {
      recursive = true;
      autosnap = true;
      autoprune = true;
      frequently = 0;
      hourly = 0;
      daily = 5;
      weekly = 0;
      monthly = 0;
      yearly = 0;
    };

    datasets."remote/borg" = {
      recursive = true;
      autosnap = true;
      autoprune = true;
      frequently = 0;
      hourly = 0;
      daily = 5;
      weekly = 0;
      monthly = 0;
      yearly = 0;
    };
  };
}

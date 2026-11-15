{ config, lib, ... }:

{
  useDisko = true;

  disko.devices = lib.mkIf config.useDisko {
    disk = {
      os = {
        type = "disk";
        device = "/dev/nvme0n1";
        content = {
          type = "gpt";
          partitions = {
            boot = {
              size = "512M";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            swap = {
              size = "4G";
              content = {
                type = "swap";
                resumeDevice = true;
              };
            };
            root = {
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };

      data = {
        type = "disk";
        device = "/dev/disk/by-id/ata-Samsung_SSD_850_PRO_512GB_S250NXAH208273Y";
        content = {
          type = "gpt";
          partitions.lvm = {
            size = "100%";
            content = {
              type = "lvm_pv";
              vg = "data";
            };
          };
        };
      };

      t9a = {
        type = "disk";
        device = "/dev/disk/by-id/usb-Samsung_PSSD_T9_S742NJ0WA07938L-0:0";
        content = {
          type = "gpt";
          partitions = {
            zfs = {
              size = "100%";
              content = {
                type = "zfs";
                pool = "backup";
              };
            };
          };
        };
      };

      t9b = {
        type = "disk";
        device = "/dev/disk/by-id/usb-Samsung_PSSD_T9_S742NJ0WA08324B-0:0";
        content = {
          type = "gpt";
          partitions = {
            zfs = {
              size = "100%";
              content = {
                type = "zfs";
                pool = "backup";
              };
            };
          };
        };
      };
    };

    zpool = {
      backup = {
        type = "zpool";
        mode = "mirror";

        options = {
          ashift = "12";
          autoexpand = "on";
          autotrim = "on";
        };

        rootFsOptions = {
          mountpoint = "none";
          compression = "lz4";
          atime = "off";
          xattr = "sa";
          dnodesize = "auto";
          "com.sun:auto-snapshot" = "false";
        };

        datasets = {
          borg = {
            type = "zfs_fs";
            mountpoint = "/srv/borg";
            mountOptions = [ "nofail" ];
            options = {
              recordsize = "1M";
              quota = "1.5T";
            };
          };
        };
      };
    };

    lvm_vg = {
      data = {
        type = "lvm_vg";
        lvs = { };
      };
    };
  };
}

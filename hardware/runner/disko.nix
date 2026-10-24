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
    };

    lvm_vg = {
      data = {
        type = "lvm_vg";
        lvs = { };
      };
    };
  };
}

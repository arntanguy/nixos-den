# Disk setup for the dedicated server
# It has 2 1.82TiB disks in RAID 1:
# - Data should be stored on a LUKS encrypted partition
# - The system remains not encrypted
{
  disko.devices = {
    disk = {
      sda = {
        type = "disk";
        device = "/dev/sda";
        content = {
          type = "gpt";
          partitions = {
            esp = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            os = {
              size = "512G";
              content = {
                type = "mdraid";
                name = "os";
              };
            };
            data = {
              size = "100%";
              content = {
                type = "mdraid";
                name = "data";
              };
            };
          };
        };
      };

      sdb = {
        type = "disk";
        device = "/dev/sdb";
        content = {
          type = "gpt";
          partitions = {
            esp = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot-fallback";
                mountOptions = [ "umask=0077" ];
              };
            };
            os = {
              size = "512G";
              content = {
                type = "mdraid";
                name = "os";
              };
            };
            data = {
              size = "100%";
              content = {
                type = "mdraid";
                name = "data";
              };
            };
          };
        };
      };
    };

    mdadm = {
      os = {
        type = "mdadm";
        level = 1;
        content = {
          type = "filesystem";
          format = "ext4";
          mountpoint = "/";
        };
      };

      data = {
        type = "mdadm";
        level = 1;
        content = {
          type = "luks";
          name = "cryptdata";
          # Optional: set passwordFile = "/tmp/disk.key"; for non-interactive/remote installs
          settings = {
            allowDiscards = true;
          };
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/var/lib/data";
          };
        };
      };
    };
  };
}

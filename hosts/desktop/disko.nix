# Disk layout: one encrypted bcachefs filesystem ("nixos") pooled across the
# SSD and the HDD. Writes land on the SSD and are moved to the HDD in the
# background; data read from the HDD is cached back on the SSD.
#
# Installing wipes BOTH disks:
#   echo 'passphrase' > /tmp/disk.key
#   sudo nix run github:nix-community/disko -- \
#     --mode destroy,format,mount hosts/desktop/disko.nix \
#     [--arg ssdDisk '"/dev/disk/by-id/..."'] [--arg hddDisk '"/dev/disk/by-id/..."']
#   sudo nixos-install --flake .#desktop
#
# The NixOS configuration imports this with the defaults below; only the
# fileSystems it generates matter there, and they refer to the filesystem by
# UUID, not to these disk paths.
{
  ssdDisk ? "/dev/disk/by-id/ata-GIGABYTE_GP-GSTFS31480GNTD_SN195108918310",
  hddDisk ? "/dev/disk/by-id/ata-WDC_WD10EZEX-75WN4A1_WD-WCC6Y3VSRS2Y",
  ...
}:

{
  disko.devices = {
    disk = {
      ssd = {
        type = "disk";
        device = ssdDisk;
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              type = "EF00";
              size = "2G";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "umask=0077"
                  "discard"
                ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "bcachefs";
                filesystem = "nixos";
                label = "ssd";
                # bcachefs discard is a per-device option, so it is set
                # here, on the SSD only.
                extraFormatArgs = [ "--discard" ];
              };
            };
          };
        };
      };

      hdd = {
        type = "disk";
        device = hddDisk;
        content = {
          type = "gpt";
          partitions.root = {
            size = "100%";
            # 2048 512-byte sectors = 1 MiB, a multiple of the 4 KiB
            # physical sector size (this is sgdisk's default, made explicit).
            alignment = 2048;
            content = {
              type = "bcachefs";
              filesystem = "nixos";
              label = "hdd";
            };
          };
        };
      };
    };

    bcachefs_filesystems.nixos = {
      type = "bcachefs_filesystem";
      # Setting a password file makes disko pass `--encrypted` to
      # `bcachefs format` (reading the passphrase from this file) and unlock
      # the filesystem before mounting it. Listing `--encrypted` in
      # extraFormatArgs as well would pass it twice. The file only exists on
      # the installer; at boot the passphrase is asked for in stage 1.
      passwordFile = "/tmp/disk.key";
      extraFormatArgs = [
        "--compression=zstd"
        "--background_compression=zstd"
        "--foreground_target=ssd"
        "--promote_target=ssd"
        "--background_target=hdd"
      ];
      mountpoint = "/";
    };
  };
}

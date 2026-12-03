{ den, ... }: {
  # host aspect
  den.aspects.ardell = {
    includes = with den.aspects; [
      den.aspects.common # nix settings, openssh, init user passwords
      den.aspects.nvidia
      den.aspects.terminal-tools-base
      den.aspects.laptop
      # LIRMM
      den.aspects.lirmm.common
      den.aspects.lirmm.teams.idh
    ];

    # XXX: freeform
    # XXX: better format
    ipSuffix = "42";
    ethernetInterface = "eth0";

    # host NixOS configuration
    nixos =
      { host, pkgs, ... }:
      {
        imports = [
          ./_hardware-configuration.nix
        ];

        # Bootloader
        boot.loader = {
          systemd-boot.enable = false;
          grub.enable = true;
          grub.device = "nodev";
          grub.theme = pkgs.fetchFromGitHub {
            owner = "shvchk";
            repo = "fallout-grub-theme";
            rev = "80734103d0b48d724f0928e8082b6755bd3b2078";
            sha256 = "sha256-7kvLfD6Nz4cEMrmCA9yq4enyqVyqiTkVZV5y4RyUatU=";
          };
          grub.efiSupport = true;
          grub.useOSProber = true;
          efi.canTouchEfiVariables = true;
        };
        boot = {
          kernelPackages = pkgs.linuxPackages;
          supportedFilesystems = [ "ntfs" ];
        };
      };
  };
}

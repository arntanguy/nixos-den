{ inputs, den, ... }: {
  # host aspect
  den.aspects.arntanguy-kai = {
    includes = [
      den.aspects.common # nix settings, openssh, init user passwords
      den.aspects.terminal-tools-base
      # den.aspects.laptop
      # LIRMM
      # den.aspects.lirmm.common
      # den.aspects.lirmm.teams.idh
    ];

    # host NixOS configuration
    nixos =
      { host, pkgs, ... }:
      {
        imports = [
          inputs.disko.nixosModules.default
          ./_disk-config.nix
          # ./_hardware-configuration.nix
        ];

        boot.loader = {
          efi = {
            canTouchEfiVariables = false;
            efiSysMountPoint = "/boot";
          };
          grub = {
            enable = true;
            efiSupport = true;
            efiInstallAsRemovable = true;
            device = "nodev";
          };
        };

        boot.swraid.enable = true;

        environment.systemPackages = [ pkgs.hello ];
      };
  };
}

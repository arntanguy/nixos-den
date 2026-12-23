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
      den.aspects.arntanguy-kai.authorized-yubikey

      # Web Apps
      den.aspects.web-apps.immich
      den.aspects.arntanguy-kai.web-apps.arntanguy-fr-docker
      den.aspects.arntanguy-kai.web-apps.wanderer
      den.aspects.arntanguy-kai.web-apps.vaultwarden
    ];

    # host NixOS configuration
    nixos =
      {
        host,
        lib,
        pkgs,
        ...
      }:
      assert lib.assertMsg (lib.hasAttr "email" host)
        "arntanguy-kai: host ${host.hostName} must have a 'email' attribute";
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
        boot.swraid.mdadmConf = ''
          MAILADDR=${host.email}
        '';

        environment.systemPackages = [ pkgs.hello ];
        time.timeZone = "Europe/Paris";
      };
  };
}

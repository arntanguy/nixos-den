{ inputs, den, ... }:
{
  flake-file.inputs = {
    microvm-github-runners.url = "github:OSSystems/microvm-github-runners";
    microvm-github-runners.inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.devops.microvm-github-runners.arntanguy-sandbox = {
    nixos =
      {
        host,
        lib,
        config,
        ...
      }:
      {

        # this gets overwritten wrongly as "microvm-nix", thus removing wheel by this module
        nix.settings.allowed-users = [
          "@wheel"
          "microvm-nix"
        ];

        # Define secrets
        sops = lib.mkIf (host.enableSecrets or false) {
          # User-level secrets managed entirely within Home Manager
          secrets = {
            "data/microvm-github-runners/arntanguy-sandbox/githubapp-privateKeyFile" = {
              sopsFile = ./secrets.yaml;
            };
          };
        };

        # in your NixOS configuration
        imports = [ inputs.microvm-github-runners.nixosModules.default ];

        services.microvm-github-runners = {
          enable = true;
          urls = [
            # all share the host
            "https://github.com/arntanguy-sandbox"
            # "https://github.com/my-other-org"
          ];
          githubApp = {
            id = "6026946";
            privateKeyFile =
              config.sops.secrets."data/microvm-github-runners/arntanguy-sandbox/githubapp-privateKeyFile".path;
          };
          network.externalInterface = "wlp2s0"; # "${host.ethernetInterface}";

          # diskReservePercent = 10;
          # memReservePercent = 60;

          # Anything jobs need on top of the base image.
          guestModules = [
            ({ pkgs, ... }: {
              microvm-github-runner.packages = with pkgs; [
                git
                git-lfs
                openssh
                nodejs_24
                gcc
                gnumake
                jq
                nix # needed by cachix action
              ];
            })
          ];
        };
      };
  };
}

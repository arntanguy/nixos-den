# Developpement tools to work with the Joint Robotics Laboratory (JRL-AIST, Tsukuba) ecosystem
{ den, inputs, ... }:
{
  # User-specific terminal interfaces, CLIs, and GUIs
  den.aspects.devel.jrl = {
    includes = [
      den.aspects.devel.nix
      den.aspects.devel.github
      den.aspects.devel.docker
      den.aspects.devel.vscode
      den.aspects.devel.pre-commit
      den.aspects.devel.lazygit
    ];

    nixos =
      {
        config,
        host,
        lib,
        ...
      }:
      {
        nix = {
          # makes nix run nixpkgs#... use the same nixpkgs as the system by default
          registry.nixpkgs.flake = inputs.nixpkgs;
          settings = {
            trusted-users = [
              "root"
            ];

            substituters = [
              "https://gepetto.cachix.org"
              "https://mc-rtc-nix.cachix.org"
              "https://attic.arntanguy.fr/mc-rtc-nix-private"
              "https://attic.iid.ciirc.cvut.cz/ros"
            ];

            trusted-public-keys = [
              "gepetto.cachix.org-1:toswMl31VewC0jGkN6+gOelO2Yom0SOHzPwJMY2XiDY="
              "mc-rtc-nix.cachix.org-1:5M3sLvHXJCep4wc1tQl7QuFWL2eH2I0jkuvWtqJDYQs="
              "mc-rtc-nix-private:jXpQCG0bFJIJxAuQpHQEyRsF+PyUcvIyFmnBcR5kEuo="
              "ros:JR95vUYsShSqfA1VTYoFt1Nz6uXasm5QrcOsGry9f6Q="
            ];
          };
          extraOptions = ''
            # Ensure we can still build when missing cache server is not accessible
            fallback = true
          '';
        };

        # Create a /etc/nix/netrc file with a github token to access private repositories
        # from within nix sandbox
        sops = lib.mkIf (host.enableSecrets or false) {
          secrets = {
            "data/attic/mc-rtc-nix-private" = {
              sopsFile = ./secrets.yaml;
            };
          };
          # XXX: will this work if another module tries to override it?
          templates.netrc = {
            content = ''
              machine attic.arntanguy.fr
                  login mc-rtc-nix-private
                  password ${config.sops.placeholder."data/attic/mc-rtc-nix-private"}
            '';
            mode = "0400";
            path = "/etc/nix/netrc";
          };
        };
        # allow sandboxed builds access to private repositories
        nix.settings.netrc-file = lib.mkIf (host.enableSecrets or false) "/etc/nix/netrc";
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          jrl-cmakemodules
          cloudsmith-cli
          ccache
        ];
      };
  };
}

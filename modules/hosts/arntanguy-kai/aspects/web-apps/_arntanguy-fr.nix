#
# Natively deploy the blog-nextjs website
#
# This works, but requires the whole repository to be pulled as input
#
# This is too heavy (several Gb). Thus we use arntanguy-fr-docker.nix to pull a docker image server-side instead
#
{ inputs, ... }:
{
  flake-file.inputs = {
    arntanguy-fr.url = "github:arntanguy/blog-nextjs?ref=deploy-nixos";
    arntanguy-fr.inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.arntanguy-kai.web-apps.arntanguy-fr = {
    nixos = { host, ... }: {
      imports = [ inputs.arntanguy-fr.nixosModules.default ];
      services.blog-nextjs = {
        enable = true;
        nginx.enable = true;
        nginx.domain = "blog-kai.${host.public-uri}";
        nginx.acmeEmail = host.email;
        port = 3000;
        environment = {
          # Optional application environment variables.
        };
      };
    };
  };
}

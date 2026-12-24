# Deploy the nextjs-blog using pre-built docker image.
# The image is built by CI and pushed to dockerhub.io
# The image is pulled at activation (server-side)
{ den, ... }:
{
  den.aspects.arntanguy-kai.web-apps.arntanguy-fr-docker = {
    nixos =
      {
        config,
        host,
        lib,
        ...
      }:
      assert lib.assertMsg (lib.hasAttr "public-uri" host)
        "blog: host ${host.hostName} must have a public-uri attribute";
      assert lib.assertMsg (lib.hasAttr "email" host)
        "blog: host ${host.hostName} must have an email attribute";
      {
        virtualisation.docker.enable = true;

        virtualisation.oci-containers = {
          backend = "docker";
          containers.blog-nextjs = {
            image = "ghcr.io/arntanguy/blog-nextjs:latest";
            pull = "always";
            ports = [ "127.0.0.1:3000:3000" ];
            environment = {
              HOSTNAME = "0.0.0.0";
              NODE_ENV = "production";
              PORT = "3000";
            };
            autoStart = true;
          };
        };

        # The OCI module pulls with --pull=always whenever this service starts.
        # Make every NixOS generation restart it, so a switch downloads the
        # image currently published by CI.
        systemd.services."docker-blog-nextjs".restartTriggers = [
          config.system.nixos.label
        ];

        services.nginx = {
          enable = true;
          recommendedProxySettings = true;
          recommendedTlsSettings = true;
          virtualHosts."${host.public-uri}" = {
            enableACME = true;
            forceSSL = true;
            locations."/" = {
              proxyPass = "http://127.0.0.1:3000";
              proxyWebsockets = true;
            };
            # Ensure that static files are served correctly
            locations."/static" = {
              proxyPass = "http://127.0.0.1:3000/static";
              proxyWebsockets = true;
            };
            locations."/_next" = {
              proxyPass = "http://127.0.0.1:3000/_next";
              proxyWebsockets = true;
            };
          };
        };

        security.acme = {
          acceptTerms = true;
          defaults.email = host.email;
        };

        networking.firewall.allowedTCPPorts = [
          80
          443
        ];
      };
  };
}

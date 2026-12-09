{ den, ... }:
{
  # See https://wiki.nixos.org/wiki/Immich
  # and https://wiki.nixos.org/wiki/Nginx
  den.aspects.web-apps.immich = {

    includes = [
      # push server status events from a local msmtp server
      den.aspects.server.send-mail
    ];

    nixos =
      {
        config,
        host,
        lib,
        ...
      }:
      assert lib.assertMsg (lib.hasAttr "public-uri" host)
        "immich: host ${host.hostName} must have a public-uri attribute";
      assert lib.assertMsg (lib.hasAttr "email" host)
        "immich: host ${host.hostName} must have an email attribute";
      {
        services.immich.enable = true;
        services.immich.port = 2283;
        services.immich.user = "immich";
        services.immich.mediaLocation = "/var/lib/immich";

        networking.firewall = {
          enable = true;
          allowedTCPPorts = [
            80
            443
          ]; # Allow HTTP and HTTPS
        };

        services.nginx.enable = true;
        services.nginx.virtualHosts."immich-kai.${host.public-uri}" = {
          enableACME = true;
          forceSSL = true;
          locations."/" = {
            proxyPass = "http://[::1]:${toString config.services.immich.port}";
            proxyWebsockets = true;
            recommendedProxySettings = true;
            extraConfig = ''
              client_max_body_size 50000M;
              proxy_read_timeout   600s;
              proxy_send_timeout   600s;
              send_timeout         600s;
            '';
          };
        };

        security.acme = {
          # Accept the CA’s terms of service. The default provider is Let’s Encrypt, you can find their ToS at https://letsencrypt.org/repository/.
          acceptTerms = true;
          # Optional: You can configure the email address used with Let's Encrypt.
          # This way you get renewal reminders (automated by NixOS) as well as expiration emails.
          defaults.email = host.email;
        };

        # Following Immichs backup docs and backup script an automated backup using Borg backup could look something like this:
        # Make sure to manually create a borg repo at the desired location beforehand with sudo borg init --encryption=none <path-to-borg-repo>
        services.borgbackup.jobs."Immich" = {
          paths = config.services.immich.mediaLocation;
          repo = "/var/backups/immich/borg";
          startAt = "1 04:00"; # 1st day of the month at 04:00 AM
          compression = "zstd";
          encryption.mode = "none";
          prune.keep = {
            last = 2;
          };
        };
      };
  };
}

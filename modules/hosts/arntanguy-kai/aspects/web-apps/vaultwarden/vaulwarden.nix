# Migration notes when moving to a new server
# - 24h before, lower the TTL of the DNS record from 24h to 5mn
# - Stop this vaultwarden service
# - Copy the data folder /var/lib/vaultwarden over to the new server
# - Change the DNS record to the new server
# - Wait until it propagages (5mn). Check with `nix run nixpkgs#dig -- vault.arntanguy.fr A +noall +answer` until the correct new server IP appears.
# - Deploy your new vaultwarden configuration on the new server
# - Profit.
#
# Important note: YubiKey 2FA relies on the domain name staying the same. If the domain name changes, YubiKey 2FA will fail.
# If needed 2FA can be disabled from the admin panel https://vault.arntanguy.fr/admin or using the 2FA-recovery-code
{ den, ... }:
{
  den.aspects.arntanguy-kai.web-apps.vaultwarden = {
    includes = [
      den.aspects.arnaud.sops
      den.aspects.server.send-mail
    ];

    nixos =
      {
        config,
        host,
        lib,
        pkgs,
        ...
      }:
      assert lib.assertMsg (lib.hasAttr "public-uri" host)
        "wanderer: host ${host.hostName} must have a public-uri attribute";
      if !host.enableSecrets then
        builtins.trace "vaultwarden: host ${host.hostName} has enableSecrets=false, disabling vaultwarden"
          { }
      else
        {

          sops = {
            secrets = {
              # generated with `openssl rand -hex 32`
              "data/vaultwarden" = {
                sopsFile = ./secrets.yaml;
              };
            };
          };
          services.vaultwarden = {
            enable = true;
            backupDir = "/var/local/vaultwarden/backup";
            # in order to avoid having  ADMIN_TOKEN in the nix store it can be also set with the help of an environment file
            # be aware that this file must be created by hand (or via secrets management like sops or agenix)
            environmentFile = config.sops.secrets."data/vaultwarden".path;
            config = {
              # Refer to https://github.com/dani-garcia/vaultwarden/blob/main/.env.template
              DOMAIN = "https://vault.${host.public-uri}";
              SIGNUPS_ALLOWED = false;

              ROCKET_ADDRESS = "127.0.0.1";
              ROCKET_PORT = 8222;
              ROCKET_LOG = "critical";

              # This example assumes a mailserver running on localhost,
              # thus without transport encryption.
              # If you use an external mail server, follow:
              #   https://github.com/dani-garcia/vaultwarden/wiki/SMTP-configuration
              SMTP_HOST = "127.0.0.1";
              SMTP_PORT = 25;
              SMTP_SECURITY = "off";

              SMTP_FROM = "admin@vault.${host.public-uri}";
              SMTP_FROM_NAME = "${host.public-uri} Bitwarden server";

              WEBSOCKET_ENABLED = true;
              EXPERIMENTAL_CLIENT_FEATURE_FLAGS = "ssh-key-vault-item,ssh-agent";
            };
          };

          services.nginx.virtualHosts."vault.${host.public-uri}" = {
            enableACME = true;
            forceSSL = true;
            locations."/" = {
              proxyPass = "http://127.0.0.1:${toString config.services.vaultwarden.config.ROCKET_PORT}";
              proxyWebsockets = true;
            };
          };
        };
  };
}

{ den, ... }:
{
  # See https://wiki.nixos.org/wiki/wanderer
  # and https://wiki.nixos.org/wiki/Nginx
  den.aspects.arntanguy-kai.web-apps.wanderer = {

    includes = [
      den.aspects.arnaud.sops
      # push server status events from a local msmtp server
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
      assert lib.assertMsg (lib.hasAttr "email" host)
        "wanderer: host ${host.hostName} must have an email attribute";
      if !host.enableSecrets then
        builtins.trace "wanderer: host ${host.hostName} has enableSecrets=false, disabling wanderer" { }
      else
        {
          sops = {
            secrets = {
              # generated with `openssl rand -hex 32`
              "data/wanderer/MEILI_MASTER_KEY" = {
                sopsFile = ./secrets.yaml;
              };
              # generated with `openssl rand -hex 32`
              "data/wanderer/POCKETBASE_PROXY_SECRET" = {
                sopsFile = ./secrets.yaml;
              };
              # generated with `openssl rand -hex 16`
              "data/wanderer/POCKETBASE_ENCRYPTION_KEY" = {
                sopsFile = ./secrets.yaml;
              };
              "data/wanderer/PROTOMAPS_API_KEY" = {
                sopsFile = ./secrets.yaml;
              };
            };
          };

          services.meilisearch.masterKeyFile = config.sops.secrets."data/wanderer/MEILI_MASTER_KEY".path;
          environment.systemPackages = [ pkgs.pmtiles ];
          services.wanderer =
            let
              myWanderer = pkgs.wanderer.overrideAttrs (
                finalAttrs: prevAttrs: {
                  version = "0.21.2-unstable-12-10-2026";
                  src = pkgs.fetchFromGitHub {
                    owner = "open-wanderer";
                    repo = "wanderer";
                    rev = "9d2e11823b6d96223a1a47b8d859222dd02781bb";
                    hash = "sha256-L5/rYqS27FJ/1BX+CfCcltRFl52rNKCh1bm1cSYICUQ=";
                  };

                  nativeBuildInputs = (prevAttrs.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
                  postFixup = (prevAttrs.postFixup or "") + ''
                    wrapProgram $out/bin/wanderer \
                      --suffix PATH : ${pkgs.lib.makeBinPath [ pkgs.pmtiles ]}
                  '';
                  doCheck = false;
                  # If main wanderer Go modules changed in this commit, uncomment and get its hash:
                  # vendorHash = pkgs.lib.fakeHash;

                  passthru = prevAttrs.passthru // {
                    web =
                      (prevAttrs.passthru.web.override {
                        wanderer = finalAttrs.finalPackage;
                      }).overrideAttrs
                        (
                          webFinal: webPrev: {
                            src = finalAttrs.src;
                            sourceRoot = "${finalAttrs.src.name}/web";
                            npmDepsHash = pkgs.lib.fakeHash;
                            npmDeps = pkgs.fetchNpmDeps {
                              fetcherVersion = 2;
                              src = finalAttrs.src;
                              sourceRoot = "${finalAttrs.src.name}/web";
                              name = "${webPrev.pname}-${finalAttrs.version}-npm-deps-v2";
                              # Step 1: keep pkgs.lib.fakeHash, run nixos-rebuild switch to get `got: sha256-...`
                              # Step 2: replace pkgs.lib.fakeHash below with that `sha256-...` string and rebuild
                              hash = "sha256-Z7CNTjU9TaafrhNRidM4MvsuRgoAq1QP/I39NmkvoDQ=";
                            };
                          }
                        );

                    plugins = pkgs.lib.genAttrs [ "hammerhead" "komoot" "strava" ] (
                      id:
                      prevAttrs.passthru.plugins.${id}.overrideAttrs (
                        plugFinal: plugPrev: {
                          src = finalAttrs.src;
                          # If komoot/strava go.mod changed in this commit and fails vendorHash, uncomment below:
                          # vendorHash = pkgs.lib.fakeHash;
                        }
                      )
                    );
                  };
                }
              );
            in
            {
              enable = true;
              port = 3100;
              package = myWanderer;

              settings = {
                ORIGIN = "https://wanderer.arntanguy.fr";
                POCKETBASE_SMTP_ENABLED = false;
                POCKETBASE_SMTP_SENDER_NAME = "wanderer";
                VALHALLA_URL = "https://valhalla1.openstreetmap.de";
                PUBLIC_DISABLE_SIGNUP = true;
                DEBUG = true;
              };
              secrets = {
                POCKETBASE_ENCRYPTION_KEY = config.sops.secrets."data/wanderer/POCKETBASE_ENCRYPTION_KEY".path;
                POCKETBASE_PROXY_SECRET = config.sops.secrets."data/wanderer/POCKETBASE_PROXY_SECRET".path;
                PROTOMAPS_API_KEY = config.sops.secrets."data/wanderer/PROTOMAPS_API_KEY".path;
              };
              plugins = with myWanderer.plugins; [
                komoot
                strava
              ];
            };

          networking.firewall = {
            enable = true;
            allowedTCPPorts = [
              80
              443
            ]; # Allow HTTP and HTTPS
          };

          services.nginx = {
            enable = true;
            recommendedProxySettings = true;
            recommendedTlsSettings = true;
            virtualHosts."wanderer.${host.public-uri}" = {
              enableACME = true;
              forceSSL = true;
              locations."/" = {
                proxyPass = "http://127.0.0.1:${toString config.services.wanderer.port}";
                proxyWebsockets = true;
              };
            };
          };

          security.acme = {
            # Accept the CA’s terms of service. The default provider is Let’s Encrypt, you can find their ToS at https://letsencrypt.org/repository/.
            acceptTerms = true;
            # Optional: You can configure the email address used with Let's Encrypt.
            # This way you get renewal reminders (automated by NixOS) as well as expiration emails.
            defaults.email = host.email;
          };
        };
  };
}

{
  den.aspects.server.send-mail = {
    nixos =
      {
        config,
        host,
        lib,
        ...
      }:
      assert lib.assertMsg (lib.hasAttr "public-uri" host)
        "immich: host ${host.hostName} must have a public-uri attribute";
      {
        programs.msmtp = {
          enable = true;
          accounts = {
            default = {
              auth = false;
              host = "localhost"; # Pointing to your own Postfix server
              user = "msmtp@${host.public-uri}"; # Your email address
              from = "msmtp@${host.public-uri}"; # Add this line
              # No password needed if using local SMTP
            };
          };
        };
      };
  };
}

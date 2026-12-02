{ den, lib, ... }:
{
  # user aspect
  den.aspects.arnaud-server = { host, ... }: {
    includes =
      with den.batteries;
      [
        define-user
        primary-user # admin with sudo rights, adds to wheel and networkmanager groups
        hostname
      ]
      ++ (with den.aspects; [
        # user specific aspects
        arnaud.nvim
        arnaud.fish
        # arnaud.git
        # arnaud.sops
        # arnaud.syncthing
      ]);

    nixos =
      { user, ... }:
      {
        users.users.${user.name} = {
          extraGroups = [
            "dialout"
            "plugdev"
            "wireshark"
            "docker"
            "input"
          ];
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ ];
      };

    # user can provide NixOS configurations
    # to any host it is included on
    # evaluates when the den.aspect.arnaud is listed in host's apects list
    # ex: setup ssh authorized keys, sudo rights etc on a remote server
    # TODO: investigate deeper how to use it
    provides.to-hosts.nixos = { pkgs, ... }: { };
  };
}

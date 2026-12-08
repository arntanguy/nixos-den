{
  den.aspects.trusted-user = { user, ... }: {
    provides.to-hosts = {
      nixos.nix.settings.trusted-users = [ user.userName ];
    };
  };
}

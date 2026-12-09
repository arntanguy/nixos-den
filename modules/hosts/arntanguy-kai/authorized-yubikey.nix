{ den, lib, ... }:
{
  # TODO: generalize
  den.aspects.arntanguy-kai.authorized-yubikey = {
    nixos =
      { user, lib, ... }:
      let
        keyPath = ../../users/${user.name}/yubikey/yubikey.pub;
      in
      lib.optionalAttrs (builtins.pathExists keyPath) {
        users.users.${user.name}.openssh.authorizedKeys.keys =
          builtins.trace "setting authorized yubikey for user ${user.name}"
            [
              (lib.strings.trim (builtins.readFile keyPath))
            ];
      };
  };
}

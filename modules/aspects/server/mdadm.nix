{
  den.aspects.mdadm = {
    nixos =
      { lib, host, ... }:
      assert lib.assertMsg (lib.hasAttr "email" host)
        "mdadm: host ${host.hostName} must have a 'email' attribute";
      {
        mdadm = {
          mailaddr = "${host.email}";
        };
      };
  };
}

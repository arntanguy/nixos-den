{
  den.aspects.arnaud.ssh = {
    homeManager =
      {
        config,
        ...
      }:

      {
        home.file.".ssh/config" = {
          source = config.lib.file.mkOutOfStoreSymlink ./config;
          force = true;
        };
        programs.ssh = {
          enableDefaultConfig = false;
          enable = true;
        };
      };
  };
}

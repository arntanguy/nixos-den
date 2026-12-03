{ den, ... }:
{
  den.aspects.desktop-apps = {
    includes = [
      den.aspects.nautilus
    ];

    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        blender
        meshlab
        vlc
        # 3D printing
        prusa-slicer
      ];
    };

    homeManager =
      { ... }:
      {
        programs.firefox.enable = true;
      };
  };
}

{ moduleWithSystem, inputs, ... }:
let
  common = moduleWithSystem (
    { pkgs, self', ... }: {
      environment.systemPackages = [
        pkgs.fastfetch
        self'.packages.hyfetch
      ];
    }
  );
in
{
  perSystem = { pkgs, ... }: {
    packages.hyfetch = inputs.wrappers.wrappers.hyfetch.wrap {
      inherit pkgs;
      settings = {
        preset = [
          "transgender"
          "lesbian"
          "transbian"
        ];
        mode = "rgb";
        auto_detect_light_dark = true;
        light_dark = "light";
        lightness_per_theme = {
          light = 0.85;
          dark = 0.6;
        };
        color_align = {
          mode = "horizontal";
        };
        backend = "fastfetch";
        args = null;
        distro = null;
        pride_month_disable = false;
        custom_ascii_path = null;
        custom_presets = null;
        palette_glyph = null;
        palette_type = null;
      };
    };
  };

  flake.nixosModules.hyfetch = common;
  flake.darwinModules.hyfetch = common;
}

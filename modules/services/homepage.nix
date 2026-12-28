{ lib, ... }: {
  flake.nixosModules.homepage = { config, ... }: {
    options.my.homepage = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "butterfly";
      };
      port = lib.mkOption {
        type = lib.types.port;
        default = 8082;
      };
    };

    config =
      let
        inherit (config.my) domain;
        inherit (config.my.homepage) subdomain;
        inherit (config.my.homepage) port;
      in
      {
        services.homepage-dashboard = {
          enable = true;
          listenPort = port;
          allowedHosts = "${subdomain}.${domain}";
          services = [
            {
              Monitoring = [
                { Blackbird.href = "https://blackbird.${domain}"; }
              ];
            }
            {
              Media = [
                { Firefly.href = "https://firefly.${domain}"; }
                { Owl.href = "https://owl.${domain}"; }
                { Magpie.href = "https://magpie.${domain}"; }
              ];
            }
            {
              Reading = [
                { Dormouse.href = "https://dormouse.${domain}"; }
                { Cricket.href = "https://cricket.${domain}"; }
              ];
            }
            {
              Other = [
                { Snail.href = "https://snail.${domain}"; }
                { Tangled.href = "https://tangled.org/undefbloom.com"; }
                { Cuckoo.href = "https://cuckoo.${domain}"; }
              ];
            }
          ];
        };

        my.proxy.${subdomain}.port = port;
      };
  };
}

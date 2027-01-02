{ lib, ... }: {
  flake.nixosModules.beszel-hub = { config, ... }: {
    options.my.beszel = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "mole";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8090;
      };
    };

    config =
      let
        domain = config.my.domain;
        subdomain = config.my.beszel.subdomain;
        port = config.my.beszel.port;
      in
      {
        services.beszel.hub = {
          enable = true;
          port = port;
          environment = {
            APP_URL = "https://${subdomain}.${domain}";
            DISABLE_PASSWORD_AUTH = "true";
            MFA_OTP = "superusers";
          };
        };

        my.proxy.${subdomain}.port = port;
      };
  };
}

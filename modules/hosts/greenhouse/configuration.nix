{ self, ... }: {
  flake.nixosModules.greenhouseConfiguration = { pkgs, config, ... }: {
    imports = [ ./_hardware-configuration.nix ];

    networking.hostName = "greenhouse";
    my.domain = "undefbloom.com";
    my.trustedProxies = [
      "100.92.151.69"
      "127.0.0.1"
      "::1"
    ];

    # Setup Tangled Knot
    my.tangled.admin-dids = [ "did:plc:7v6wpxtgnwe3bsikcuoczgpi" ];

    # Setup git mirroring
    my.git-mirror.repos = {
      nixos = {
        from = "https://tangled.org/did:plc:b4bpdmf67tugkzz67h3cdzu6";
        to = "git@github.com:undefbloom/nixos.git";
      };

      moss = {
        from = "https://tangled.org/did:plc:2djjze2aopbpapzbcan7pqwr";
        to = "git@github.com:undefbloom/moss.git";
      };

      nvim = {
        from = "https://tangled.org/did:plc:ycreevsu5cnbtf45bqspe74s";
        to = "git@github.com:undefbloom/nvim.git";
      };

      valolink = {
        from = "https://tangled.org/did:plc:dtpm3sugbwlsnh3gray4cyou";
        to = "git@github.com:undefbloom/valolink.git";
      };

      yeet-mc = {
        from = "https://tangled.org/did:plc:tjcyaf4xqxyiabkphy3io2zx";
        to = "git@github.com:undefbloom/yeet-mc.git";
      };

      undefbloom = {
        from = "https://tangled.org/did:plc:bbz4fwzyohrijpxdoc34gapg";
        to = "git@github.com:undefbloom/undefbloom.git";
      };
    };

    # Enable NFS
    boot.supportedFilesystems = [ "nfs" ];

    # Setup SOPS to point to the actual file
    sops.defaultSopsFile = "${self}/secrets/greenhouse.yaml";

    # Configure Caddy
    my.caddy.acmeEmail = "lea@anhalt.me";

    # LUKS drive encryption setup
    security.tpm2.enable = true;

    # Root
    boot.initrd.luks.devices."luks-7447c187-d660-47dd-853e-e6ca3415225d" = {
      device = "/dev/disk/by-uuid/7447c187-d660-47dd-853e-e6ca3415225d";
      crypttabExtraOpts = [ "tpm2-device=auto" ];
    };

    # Swap
    boot.initrd.luks.devices."luks-10037492-ff7c-481f-b9cc-a1e877fabea8" = {
      device = "/dev/disk/by-uuid/10037492-ff7c-481f-b9cc-a1e877fabea8";
      crypttabExtraOpts = [ "tpm2-device=auto" ];
    };

    # Configure backups
    my.backup.stopServices = [
      "forgejo"
      "jellyfin"
      "minecraft-server"
      "seerr"
      "knot-rs"
    ];
  };
}

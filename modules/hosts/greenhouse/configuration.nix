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
    my.tangled.spindle.owner-did = "did:plc:7v6wpxtgnwe3bsikcuoczgpi";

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

    # Enable NFS and mount NFS directories from soil
    boot.supportedFilesystems = [ "nfs" ];

    fileSystems."/mnt/soil/media" = {
      device = "soil:/tank/media";
      fsType = "nfs4";
      options = [
        "nfsvers=4.2"
        "_netdev"
        "x-systemd.automount"
        "noauto"
        "x-systemd.idle-timeout=600"
      ];
    };

    fileSystems."/mnt/soil/immich" = {
      device = "soil:/tank/immich";
      fsType = "nfs4";
      options = [
        "nfsvers=4.2"
        "_netdev"
        "x-systemd.automount"
        "noauto"
      ];
    };

    fileSystems."/mnt/soil/books" = {
      device = "soil:/tank/books";
      fsType = "nfs4";
      options = [
        "nfsvers=4.2"
        "_netdev"
        "x-systemd.automount"
        "noauto"
      ];
    };

    fileSystems."/mnt/soil/manga" = {
      device = "soil:/tank/manga";
      fsType = "nfs4";
      options = [
        "nfsvers=4.2"
        "_netdev"
        "x-systemd.automount"
        "noauto"
      ];
    };

    # Setup SOPS to point to the actual file
    sops.defaultSopsFile = "${self}/secrets/greenhouse.yaml";

    # Configure Caddy
    my.caddy.acmeEmail = "lea@anhalt.me";

    # Host Avatar
    services.caddy.virtualHosts.${config.my.domain}.extraConfig = ''
      handle /avatar.jpg {
        root * ${../../../res/assets}
        file_server
      }
    '';

    # Configure backups
    my.backup.stopServices = [
      "jellyfin"
      "minecraft-server"
      "factorio"
      "seerr"
      "knot-rs"
      "podman-tome"
      "radicale"
      "suwayomi-server"
      "beszel-hub"
    ];
  };
}

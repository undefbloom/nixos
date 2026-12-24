{ ... }: {
  flake.nixosModules.nfs-server = { ... }: {
    services.nfs = {
      server.enable = true;

      settings = {
        mountd.manage-gids = false;
        nfsd.vers3 = false;
        nfsd."vers4.2" = true;
      };
    };

    networking.firewall.allowedTCPPorts = [ 2049 ];
  };
}

{ ... }:
{
  flake.nixosModules.smb-server = { config, pkgs, ... }: {
    sops.secrets.samba-password = { };

    services.samba = {
      enable = true;
      openFirewall = false;
      nmbd.enable = false;
      settings = {
        global = {
          "server min protocol" = "SMB3";
          "map to guest" = "never";
          "hosts allow" = "192.168.178.0/24 100.64.0.0/10 127.0.0.1";
          "hosts deny" = "0.0.0.0/0";
        };
      };
    };

    systemd.services.samba-set-password = {
      wantedBy = [ "multi-user.target" ];
      before = [ "samba-smbd.service" ];
      serviceConfig.Type = "oneshot";
      script = ''
        p=$(cat ${config.sops.secrets.samba-password.path})
        printf '%s\n%s\n' "$p" "$p" | ${pkgs.samba}/bin/smbpasswd -s -a ${config.my.user.name}
      '';
    };

    networking.firewall.allowedTCPPorts = [ 445 ];
  };
}

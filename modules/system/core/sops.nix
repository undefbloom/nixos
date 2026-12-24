{ inputs, ... }:
let
  tools = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.sops
      pkgs.ssh-to-age
    ];
  };
in
{
  flake.nixosModules.sops = { pkgs, ... }: {
    imports = [
      inputs.sops-nix.nixosModules.sops
      tools
    ];
    sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  };

  flake.darwinModules.sops = { pkgs, ... }: {
    imports = [
      inputs.sops-nix.darwinModules.sops
      tools
    ];
    sops.age.keyFile = "/var/lib/sops-nix/key.txt";
  };
}

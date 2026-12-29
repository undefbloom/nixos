{ inputs, ... }: {
  flake.nixosModules.mango = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      foot
      fuzzel
      swaybg
      inputs.awww.packages.${pkgs.stdenv.hostPlatform.system}.awww
      mako
      hyprpolkitagent
      wl-clipboard
      cliphist
      wlsunset
    ];

    security.polkit.enable = true;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };

    xdg.portal = {
      enable = true;
      wlr.enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    };

    programs.mango.enable = true;
  };
}

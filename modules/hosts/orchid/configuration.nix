{ ... }: {
  flake.darwinModules.orchidConfiguration = { nixpkgs, pkgs, ... }: {
    nixpkgs.hostPlatform = "aarch64-darwin";
    homebrew = {
      enable = true;
      enableZshIntegration = true;
      onActivation.cleanup = "zap";
    };

    my.user.name = "tim";

    networking.hostName = "orchid";
    networking.localHostName = "orchid";
    networking.computerName = "Orchid";
    environment.variables.HOST_ICON = "";

    system.defaults = {
      dock.persistent-apps = [
        "/System/Applications/Apps.app"
        "/Applications/Search.app"
        "${pkgs.ghostty-bin}/Applications/Ghostty.app"
        "/System/Applications/Mail.app"
        "/Applications/Visual Studio Code.app"
        "/Applications/Ableton Live 12 Standard.app"
        "${pkgs.obsidian}/Applications/Obsidian.app"
        "/Applications/Steam.app"
        "${pkgs.discord}/Applications/Discord.app"
        "/System/Applications/Music.app"
      ];
      loginwindow.GuestEnabled = false;
      NSGlobalDomain.AppleInterfaceStyleSwitchesAutomatically = true;
    };
  };
}

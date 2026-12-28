{ ... }: {
  flake.nixosModules.vscode = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ vscode-fhs ];
  };

  flake.darwinModules.vscode = { pkgs, ... }: {
    # Even though nixpkgs#vscode exists, it is not compatible with Vibrancy
    # which patches the executable to enable transparency and blur. To work
    # around this limitation I will use the homebrew cask instead.
    homebrew.casks = [ "visual-studio-code" ];
  };
}

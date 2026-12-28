{ ... }: {
  flake.darwinModules.ableton-live = { ... }: {
    homebrew.casks = [ "ableton-live-standard" ];
  };
}

{
  pkgs,
  inputs,
  ...
}: let
  opencodePkgs = inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system};
  # Upstream's nix/hashes.json is stale for this revision (bun.lock changed after
  # the last hash update). Drop this override once the opencode input is bumped
  # to a revision whose nodeModules hash matches again.
  opencode = opencodePkgs.opencode.override {
    node_modules = opencodePkgs.node_modules_updater.override {
      hash = "sha256-BQe0j5I0tQfMHeodH1O0MlWeJhMgCyoJdb9u3QeVfFg=";
    };
  };
in {
  home.packages = with pkgs; [
    ollama
    opencode
  ];
}

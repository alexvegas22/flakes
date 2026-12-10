{
  pkgs,
  inputs,
  ...
}: let
  opencodePkgs = inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system};
  # Upstream's nix/hashes.json is stale for this revision (bun.lock changed after
  # the last hash update). Hash refreshed for 942af1f; drop this override once
  # the opencode input is bumped to a revision whose nodeModules hash matches.
  opencode = opencodePkgs.opencode.override {
    node_modules = opencodePkgs.node_modules_updater.override {
      hash = "sha256-mdDpx06d+ua9sjCe5WP1Y+e2CiO0ucWsORkNVeZ/+3g=";
    };
  };
in {
  home.packages = with pkgs; [
    ollama
    opencode
  ];
}

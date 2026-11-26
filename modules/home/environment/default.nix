{
  config,
  inputs,
  pkgs,
  ...
}: {
  programs.noctalia = {
    enable = true;
    # Use the flake input directly instead of lib.cleanSource so the derivation
    # matches the pre-built package on https://noctalia.cachix.org.
    package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (_: {
      src = inputs.noctalia.outPath;
    });
    settings = ./config.toml;
  };

  xdg.configFile."niri/config.kdl".source = ./config.kdl;

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 12;
  };

  gtk = {
    enable = true;
    gtk4.theme = null;
    theme = {
      name = "Gruvbox-Pink-Dark";
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme.override {
        color = "black";
      };
    };
    cursorTheme = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 12;
    };
    font = {
      name = "CaskaydiaCove Nerd Font";
      size = 11;
    };
  };
}

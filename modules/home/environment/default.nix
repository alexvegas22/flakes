{
  config,
  pkgs,
  ...
}: {
  programs.noctalia.enable = true;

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

{
  self,
  pkgs,
  lib,
  inputs,
  config,
  ...
}: {
  nix = {
    settings = {
      auto-optimise-store = true;
      experimental-features = ["nix-command" "flakes"];
      extra-substituters = ["https://noctalia.cachix.org"];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    alacritty
    docker
    fuzzel
    networkmanagerapplet
    openconnect
    git
    git-lfs
    libvirt
    pulseaudioFull
    spice
    spice-gtk
    spice-protocol
    swayidle
    swaylock
    virt-manager
    virt-viewer
    virtio-win
    virtiofsd
    wget
    win-spice
    wireguard-tools
    zsh
  ];

  environment.sessionVariables = {
    WAYLAND_DISPLAY = "wayland-1";
    NIXOS_OZONE_WL = "1";
  };

  time.timeZone = "America/Montreal";
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_CA.UTF-8";
    LC_IDENTIFICATION = "fr_CA.UTF-8";
    LC_MEASUREMENT = "fr_CA.UTF-8";
    LC_MONETARY = "fr_CA.UTF-8";
    LC_NAME = "fr_CA.UTF-8";
    LC_NUMERIC = "fr_CA.UTF-8";
    LC_PAPER = "fr_CA.UTF-8";
    LC_TELEPHONE = "fr_CA.UTF-8";
    LC_TIME = "fr_CA.UTF-8";
  };

  # nixpkgs.config.packageOverrides = super: {
  #   noto-fonts-subset = super.noto-fonts;
  # };

  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "23.05";

  nixpkgs.overlays = [
    (final: prev: {
      guile-zlib = prev.guile-zlib.overrideAttrs (old: {
        doCheck = false;
      });

      guix = prev.guix.override {
        guile-zlib = final.guile-zlib;
      };
    })
  ];
}

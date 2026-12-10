{
  config,
  pkgs,
  ...
}: {
  networking = {
    hostName = "nixos";
    extraHosts = ''
      142.137.248.40 clubetudiant.etsmtl.ca
      10.194.33.97   git.etsmtl.ca
    '';
    networkmanager.enable = true;
    networkmanager.plugins = [pkgs.networkmanager-openconnect];
    networkmanager.dns = "systemd-resolved";
    # nameservers = [ "9.9.9.9" "142.137.248.40" ];
    firewall = {
      allowedTCPPorts = [
        22 #ssh
        7656 # default sam port
        7070 # default web interface port
        4447 # default socks proxy port
        4444 # default http proxy port
      ];
      allowedUDPPorts = [
        4447 # default socks proxy port
        4444 # default http proxy port
      ];
      checkReversePath = "loose";
    };

    nat = {
      enable = true;
      enableIPv6 = true;
      externalInterface = "wlp108s0";
    };

    wg-quick.interfaces = {
      homelab = {
        autostart = true;
        address = ["10.100.0.2/32" "fd10:100::2/64"];
        privateKeyFile = "/etc/wireguard/v34l_private.key";
        dns = ["192.168.2.1"];
        mtu = 1412;
        peers = [
          {
            publicKey = "DNW2vhVwBFzOnv3O2Oyhn6ejaU3cfFT/KuExD4Czug0=";
            allowedIPs = ["0.0.0.0/0" "fd10:100::/64"];
            endpoint = "m15ty.com:51820";
            persistentKeepalive = 25;
          }
        ];
      };
    };

    networkmanager.dispatcherScripts = [
      {
        type = "basic";
        source = pkgs.writeText "wg-homelab-network-change" ''
          #!/bin/sh
          # $1 = interface, $2 = action
          case "$1" in
            # Ignore the tunnel's own events, otherwise bringing it up would
            # trigger another restart in a loop.
            homelab | wg*) exit 0 ;;
          esac
          case "$2" in
            up | dhcp4-change | dhcp6-change | connectivity-change | reapply)
              # Delegate to a oneshot unit so a burst of events coalesces
              # into one restart and the dispatcher itself returns fast.
              exec ${config.systemd.package}/bin/systemctl --no-block start wg-homelab-reconnect.service
              ;;
          esac
        '';
      }
    ];
  };

  systemd.services.wg-homelab-reconnect = {
    description = "Restart the WireGuard homelab tunnel after a network change";
    serviceConfig = {
      Type = "oneshot";
      TimeoutStartSec = "120s";
      ExecStart = pkgs.writeShellScript "wg-homelab-reconnect" ''
        ${pkgs.coreutils}/bin/sleep 3
        for attempt in 1 2 3 4 5; do
          if ${config.systemd.package}/bin/systemctl restart wg-quick-homelab.service; then
            exit 0
          fi
          # The new link may not be usable yet; back off and retry.
          ${pkgs.coreutils}/bin/sleep 5
        done
        exit 1
      '';
    };
  };

  powerManagement.resumeCommands = ''
    ${config.systemd.package}/bin/systemctl --no-block start wg-homelab-reconnect.service
  '';

  boot.kernelModules = ["wireguard"];
}

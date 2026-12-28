{ config, ... }:

{
  services.tailscale = {
    enable = true;
    interfaceName = "userspace-networking";

    extraSetFlags = [
      "--accept-dns=true"
      "--accept-routes"
      "--exit-node="
    ];

    extraDaemonFlags = [
      "--socks5-server=localhost:1055"
      "--outbound-http-proxy-listen=localhost:1055"
    ];
  };

  networking.nftables.enable = true;
  networking.firewall = {
    trustedInterfaces = [ ];

    allowedUDPPorts = [
      config.services.tailscale.port
    ];
  };

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  systemd.network.wait-online.enable = false;
  boot.initrd.systemd.network.wait-online.enable = false;
}

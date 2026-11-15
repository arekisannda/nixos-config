{ config, ... }:

{
  services.tailscale = {
    enable = true;
    extraSetFlags = [
      "--accept-dns=false"
      "--accept-routes"
      "--exit-node="
    ];
  };

  networking.nftables.enable = true;
  networking.firewall = {
    trustedInterfaces = [
      config.services.tailscale.interfaceName
    ];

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

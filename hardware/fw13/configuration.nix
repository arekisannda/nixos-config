{
  users ? [ ],
  utils,
  ...
}:

{
  pkgs,
  lib,
  nixos-hardware,
  ...
}:

let
  importFeatures = utils.modules.addFeatures [
    # system
    "base"
    "amd"
    "ssh"
    "regreet"
    "sway"
    "pipewire"
    "docker"
    "udev"
    "power-management"

    # tools
    "gpg"
    "network-tools"
    "system-tools"
    "audit"
    "dictd"
    "tailscale"

    # configuration
    "networking-steam"
  ];

  importUsers = utils.users.addUsers users;

  importHardware = [
    nixos-hardware.framework-amd-ai-300-series
    ./fixes/fingerprint.nix
    ./hardware-configuration.nix
  ];
in
{
  imports = importHardware ++ importFeatures ++ importUsers;
  disabledModules = [ ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.availableKernelModules = [
    "uas"
    "sha512"
  ];
  boot.initrd.kernelModules = [
    "sha512"
  ];
  boot.kernelParams = [
    "quiet"
  ];
  boot.kernelPackages = pkgs.linuxPackages_latest;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  hardware.fw-fanctrl = {
    enable = true;
    settings = {
      defaultStrategy = "lazy";
      strategyOnDischarging = "lazy";
    };
  };

  # Network Settings
  networking.hostName = "fw13";
  networking.networkmanager.enable = true;

  # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
  # (the default) this is the recommended approach. When using systemd-networkd it's
  # still possible to use this option, but it's recommended to use it in conjunction
  # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
  networking.useDHCP = lib.mkDefault true;
  # networking.interfaces.enp195s0f3u1u1.useDHCP = lib.mkDefault true;
  # networking.interfaces.wlp192s0.useDHCP = lib.mkDefault true;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Security Settings
  security.rtkit.enable = true;

  security.polkit.enable = true;
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
        if ((action.id == "org.freedesktop.udisks2.filesystem-mount" ||
            action.id == "org.freedesktop.udisks2.filesystem-mount-system") &&
            (subject.user == "lightdm" ||
            subject.user == "gdm" ||
            subject.user == "sddm" ||
            subject.user == "greeter")) {
            return polkit.Result.NO;
        }
    });
  '';

  security.pam.services =
    let
      gnupg = {
        enable = true;
        storeOnly = true;
        noAutostart = true;
      };
    in
    {
      sudo.fprintAuth = false;
      polkit-1.fprintAuth = false;
      swaylock.fprintAuth = true;
      hyprlock.fprintAuth = false;
      greetd = {
        fprintAuth = false;
        enableGnomeKeyring = true;
        inherit gnupg;
      };
      login = {
        fprintAuth = false;
        enableGnomeKeyring = true;
        inherit gnupg;
      };

    };

  security.tpm2 = {
    enable = true;
    pkcs11.enable = true;
    tctiEnvironment.enable = true;
  };

  # Default Services
  services.hardware.bolt.enable = true;
  services.fprintd.enable = true;
  services.fprintd.tod = {
    enable = true;
    driver = pkgs.libfprint-2-tod1-goodix;
  };
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = false;
  services.fwupd.enable = true;
  services.libinput.enable = true;
  services.printing.enable = true;
  services.udisks2.enable = true;
  services.devmon.enable = true;
  services.gvfs.enable = true;
  services.logind.settings = {
    Login = {
      HandlePowerKey = "ignore";
    };
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  time.timeZone = "America/Los_Angeles";
  i18n.defaultLocale = "en_US.UTF-8";

  users.mutableUsers = false;

  documentation.man.cache.enable = true;
  documentation.dev.enable = true;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  system.stateVersion = "26.05";
}

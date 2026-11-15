{
  users ? [ ],
  utils,
  ...
}:

{
  config,
  pkgs,
  nixos-hardware,
  stateVersion,
  ...
}:

let
  importServices = [
    ./services/kodi.nix
    ./services/jellyfin.nix
  ];

  importFeatures = utils.modules.addFeatures [
    "remote-edit"
  ];

  importUsers = utils.users.addUsers users;
in
{
  imports = [
    nixos-hardware.common-cpu-intel
    nixos-hardware.common-gpu-amd
    ./hardware-configuration.nix
  ]
  ++ importServices
  ++ importUsers
  ++ importFeatures;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = false;

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
    mirroredBoots = [
      {
        devices = [ "nodev" ];
        path = "/boot";
      }
      {
        devices = [ "nodev" ];
        path = "/boot-fallback";
      }
    ];
  };

  boot.blacklistedKernelModules = [
    "iwlwifi"
    "sdhci_pci"
  ];
  boot.initrd.systemd.enable = true;
  boot.swraid.enable = true;
  boot.swraid.mdadmConf = "MAILADDR root";

  hardware.enableRedistributableFirmware = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  security.tpm2 = {
    enable = true;
    pkcs11.enable = true;
    tctiEnvironment.enable = true;
  };

  services.fwupd.enable = true;
  services.hardware.bolt.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  services.logind.settings = {
    Login = {
      HandlePowerKey = "suspend";
    };
  };

  networking = {
    hostName = "media";
    domain = "mgmt";
  };
  networking.wireless.enable = false;
  networking.useDHCP = true;

  users.mutableUsers = false;

  time.timeZone = "America/Los_Angeles";
  i18n.defaultLocale = "en_US.UTF-8";

  sops.secrets.root_passwd = {
    key = "users/root/password";
    neededForUsers = true;
  };

  users.users.root = {
    hashedPasswordFile = config.sops.secrets.root_passwd.path;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsN57ZNMszWa7MsBYusn4LhKGBB8Myyv7F1TfPMruJP"
    ];
  };

  environment.systemPackages = [ ];

  system.stateVersion = stateVersion;
}

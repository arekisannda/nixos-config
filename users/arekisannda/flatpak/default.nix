{ ... }:
{
  services.flatpak.enable = true;
  services.flatpak.uninstallUnmanaged = true;

  services.flatpak.packages = [
    "com.usebottles.bottles"
  ];
}

{ pkgs, lib, ... }:

let
  debug = false;
in
{
  services.gpg-agent = {
    enable = true;
    enableZshIntegration = true;
    enableSshSupport = true;
    defaultCacheTtl = 2147483647;
    maxCacheTtl = 2147483647;

    pinentry = {
      package = pkgs.pinentry-rofi;
      program = "pinentry-rofi";
    };

    extraConfig = ''
      allow-preset-passphrase
    ''
    + lib.optionalString debug ''
      # temporary, to find what triggers the login prompt:
      log-file /home/arekisannda/.gnupg/agent.log
      debug ipc
    '';
  };
}

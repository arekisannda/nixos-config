{ pkgs, ... }:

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
      ttyname $GPG_TTY
      allow-preset-passphrase
      allow-loopback-pinentry
      # temporary, to find what triggers the login prompt:
      log-file /home/arekisannda/.gnupg/agent.log
      debug ipc
    '';
  };
}

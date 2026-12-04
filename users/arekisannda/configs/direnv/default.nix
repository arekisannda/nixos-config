{ ... }:

{
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
    silent = true;
  };

  xdg.configFile = {
    "direnv/lib/use_mise.sh" = {
      enable = true;
      force = true;
      text = builtins.readFile ./use_mise.sh;
    };
  };
}

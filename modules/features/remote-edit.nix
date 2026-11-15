{ pkgs, ... }:

{
  programs.tmux = {
    enable = true;
  };

  environment.systemPackages = with pkgs; [
    dtach
    inotify-tools
    neovim
  ];
}

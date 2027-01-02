{
  self,
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    syntaxHighlighting.styles = {
      comment = "fg=8,bold";
    };

    oh-my-zsh.enable = true;

    plugins = [
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
      {
        name = "powerlevel10k-config";
        src = "${self}/users/arekisannda/configs/zsh";
        file = "p10k.zsh";
      }
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
    ];

    sessionVariables = {
      PROTON_DRIVE_CREDENTIALS_STORE = config.setup.credential-store;
    };

    shellAliases = {
      ll = "ls -l";
      edit = "sudo -e";
      nixls = "sudo nix-env -p /nix/var/nix/profiles/system --list-generations";
      nixgc = "sudo nix-collect-garbage -d -v && nix-collect-garbage -d -v";
      nsch = "nix search";

      ec = "emacsclient --create-frame -nuq";
      er = "emacsclient --reuse-frame -nuq";
      en = "emacsclient -nuq";
      et = "emacsclient --tty";
      emc = "emacs";

      sm = "swaymsg";
      git = "GPG_TTY=$(tty) git";

      zload = "source ~/.zshrc";
    };

    history = {
      size = 1000000;
      ignoreAllDups = true;
      path = "$HOME/.zsh_history";
      ignorePatterns = [
        "rm *"
        "pkill *"
        "cp *"
        "zathura *"
        "swayimg *"
        "mpv *"
        "yt-dlp *"
        "pass *"
      ];
    };

    initContent =
      let
        dev_shell_prompt = lib.mkOrder 1000 ''
          prompt_dev_shell() {
            [[ -n "$DEV_SHELL" ]] || return
            p10k segment -b blue -f white -t "($DEV_SHELL)"
          }
        '';

        nix_which = lib.mkOrder 1000 ''
          nixwhich() {
            ${pkgs.coreutils-full}/bin/readlink -f "$(type -P "$1" 2>/dev/null || whence -p "$1")";
          }
          compdef '_command_names -e' nixwhich
        '';

        awake = lib.mkOrder 1000 ''
          awake() {
            if [[ $1 == <-> ]]; then
              systemd-inhibit --what=idle:sleep --why="Waiting for $1" tail --pid=$1 -f /dev/null
            else
              systemd-inhibit --what=idle:sleep --why="$*" "$@"
             fi
          }
          compdef _precommand awake
        '';

      in
      lib.mkMerge [
        dev_shell_prompt
        nix_which
        awake
      ];
  };
}

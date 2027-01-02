{
  config,
  pkgs,
  nixpkgs-unstable,
  custompkgs,
  ...
}@attr:

let
  username = "arekisannda";
  homeDirectory = "/home/${username}";
  importWithArgs = path: import path attr;
in
{
  setup = {
    credential-store = "pass";

    terminal = {
      type = "xterm-256color";
      theme = (importWithArgs ../../../modules/shared/themes/term/monokai-pro.nix);
    };

    gui = {
      theme = import ../../../modules/shared/themes/gui/yaru-grey.nix;

      wallpaper = {
        image = "${config.xdg.configHome}/swaybg/gruvbox_cave.png";
        color = "#282828";
        scaling = "center";
        lockscreenColor = "#282828";
        lockscreenScaling = "center";
      };
    };
  };

  home = {
    inherit username homeDirectory;
    stateVersion = "26.05";
  };

  home.pointerCursor = {
    enable = true;
    name = config.setup.gui.theme.cursor;
    package = pkgs.kdePackages.breeze;
    size = 24;
    x11 = {
      enable = true;
      defaultCursor = config.setup.gui.theme.cursor;
    };
    sway.enable = true;
  };

  imports = [
    (importWithArgs ../configs/borgmatic)
    (importWithArgs ../configs/dconf)
    (importWithArgs ../configs/direnv)
    (importWithArgs ../configs/emacs)
    (importWithArgs ../configs/fcitx)
    (importWithArgs ../configs/firefox)
    (importWithArgs ../configs/foot)
    (importWithArgs ../configs/fzf)
    (importWithArgs ../configs/gh)
    (importWithArgs ../configs/git)
    (importWithArgs ../configs/gpg-agent)
    (importWithArgs ../configs/hypridle)
    (importWithArgs ../configs/hyprlock)
    (importWithArgs ../configs/kvantum)
    (importWithArgs ../configs/latex)
    (importWithArgs ../configs/mime)
    (importWithArgs ../configs/mise)
    (importWithArgs ../configs/mpv)
    (importWithArgs ../configs/neovim)
    (importWithArgs ../configs/openscad)
    (importWithArgs ../configs/qt)
    (importWithArgs ../configs/ripgrep)
    (importWithArgs ../configs/rofi)
    (importWithArgs ../configs/swappy)
    (importWithArgs ../configs/sway)
    (importWithArgs ../configs/swayidle)
    (importWithArgs ../configs/swaylock)
    (importWithArgs ../configs/swaync)
    (importWithArgs ../configs/swayr)
    (importWithArgs ../configs/themes)
    (importWithArgs ../configs/tmux)
    (importWithArgs ../configs/vpn)
    (importWithArgs ../configs/waybar)
    (importWithArgs ../configs/wireproxy)
    (importWithArgs ../configs/words)
    (importWithArgs ../configs/zathura)
    (importWithArgs ../configs/zsh)
  ];

  home.sessionVariables = {
    # VIRSH_DEFAULT_CONNECT_URI = "qemu:///system";
    # ZEIT_DB = "$HOME/.config/zeit.db";
    BROWSER = "firefox";
    CALIBRE_USE_DARK_PALETTE = "1";
    DOCKER_HOST = "unix://$XDG_RUNTIME_DIR/docker.sock";
    EMACS_USER_DIRECTORY = "${config.xdg.configHome}/emacs";
    GOPATH = "$HOME/.go";
    GTK_THEME = config.setup.gui.theme.gtk;
    LSP_USE_PLISTS = "true";
  };

  systemd.user.sessionVariables = {
    GTK_THEME = config.setup.gui.theme.gtk;
  };

  home.file =
    let
      session-vars-file = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
    in
    {
      ".profile".text = ''
        [ -f "${session-vars-file}" ] && . "${session-vars-file}"
      '';
    };

  sops.secrets.yt-dlp-cookies.key = "applications/yt-dlp/cookies";
  services.protonmail-bridge.enable = true;
  services.protonmail-bridge.extraPackages = with pkgs; [ gnome-keyring ];
  services.tailscale-systray.enable = true;

  home.packages = with pkgs; [
    alarm-clock-applet
    cameractrls
    custompkgs.grimshot
    custompkgs.pikvm-util
    custompkgs.proton-drive
    custompkgs.proxy-shell
    discord
    exercism
    farge
    fscrypt
    gcr_4
    git-remote-gcrypt
    gitleaks
    imagemagick
    kicad
    krita
    pinentry-rofi
    polkit_gnome
    pre-commit
    python314Packages.python-kasa
    readability-cli
    steam
    swayimg
    thunderbird
    transmission_4-gtk
    vial
    vlc
    w3m
    xdg-user-dirs

    nixpkgs-unstable.anki-bin
    nixpkgs-unstable.antigravity-cli
    nixpkgs-unstable.bambu-studio
    nixpkgs-unstable.calibre
    nixpkgs-unstable.claude-agent-acp
    nixpkgs-unstable.claude-code
    nixpkgs-unstable.f3d
    nixpkgs-unstable.just
    nixpkgs-unstable.openscad-unstable
    nixpkgs-unstable.streamcontroller
    nixpkgs-unstable.yt-dlp

    #lsp
    custompkgs.action-languageserver
    nixpkgs-unstable.bash-language-server
    nixpkgs-unstable.c3-lsp
    nixpkgs-unstable.cmake-language-server
    nixpkgs-unstable.emacs-lsp-booster
    nixpkgs-unstable.gopls
    nixpkgs-unstable.just-lsp
    nixpkgs-unstable.ltex-ls-plus
    nixpkgs-unstable.lua-language-server
    nixpkgs-unstable.metals
    nixpkgs-unstable.nixd
    nixpkgs-unstable.openscad-lsp
    nixpkgs-unstable.pyrefly
    nixpkgs-unstable.rassumfrassum
    nixpkgs-unstable.terraform-ls
    nixpkgs-unstable.texlab
    nixpkgs-unstable.ty
    nixpkgs-unstable.yaml-language-server
    nixpkgs-unstable.zls

    bear
    c3c
    clang-tools
    cmake
    cppman
    delve
    dtach
    gcc
    gdb
    ghostscript
    glances
    gnumake
    gnuplot
    go
    gvisor
    lldb
    mermaid-cli
    meson
    multimarkdown
    ninja
    nix-index
    nixf
    nixfmt
    nodejs
    octave
    opentofu
    prettier
    ruff
    shfmt
    strace
    tack
    tlaplus
    treefmt
    uv
    valgrind
    zlib
  ];

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  programs.man.generateCaches = true;
  news.display = "silent";
}

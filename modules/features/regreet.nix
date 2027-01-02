{
  pkgs,
  lib,
  config,
  ...
}:

let
  gui = import ../shared/themes/gui/yaru-grey.nix;
  wallpaper = ../shared/themes/wallpaper/gruvbox_cave.png;

  greeterStart = pkgs.writeShellScript "greeter-start" ''
    msg=${pkgs.sway}/bin/swaymsg
    main=eDP-1

    outputs=$($msg -r -t get_outputs | ${pkgs.jq}/bin/jq -r '.[].name')
    others=$(echo "$outputs" | ${pkgs.gnugrep}/bin/grep -vx "$main")

    if ${pkgs.gnugrep}/bin/grep -qs closed /proc/acpi/button/lid/*/state; then
      # lid closed: use the external display, if there is one
      [ -n "$others" ] && $msg output "$main" disable
    elif echo "$outputs" | ${pkgs.gnugrep}/bin/grep -qx "$main"; then
      for o in $others; do
        $msg output "$o" disable
      done
    fi

    ${lib.getExe config.services.displayManager.regreet.package}
    $msg exit
  '';

  greeterSway = pkgs.writeText "greeter-sway-config" ''
    output * bg ${wallpaper} fill #282828
    output * scale 1
    default_border none
    seat * xcursor_theme ${gui.cursor} 24
    exec ${greeterStart}
  '';
in
{
  environment.sessionVariables = {
    XCURSOR_THEME = gui.cursor;
    XCURSOR_SIZE = "24";
  };

  services.greetd.settings.default_session = {
    command = "${pkgs.dbus}/bin/dbus-run-session ${pkgs.sway}/bin/sway --config ${greeterSway}";
    user = "greeter";
  };

  services.displayManager.regreet = {
    enable = true;

    font = {
      name = gui.font.propo;
      size = gui.font.size;
      package = pkgs.nerd-fonts.sauce-code-pro;
    };

    cursorTheme = {
      name = gui.cursor;
      package = pkgs.kdePackages.breeze;
    };

    settings = {
      skip_selection = true;
      GTK.application_prefer_dark_theme = true;
      appearance.greeting_msg = "";
      widget.clock = {
        format = "%a %b %d %Y %I:%M %p";
        label_width = 600;
      };
    };

    extraCss = ''
      window, window.background {
        background-color: #282828;
        background-image: url("file://${wallpaper}");
        background-size: cover;
        background-position: center;
        background-repeat: no-repeat;
      }

      frame, frame.background {
        background: transparent;
        border: none;
        box-shadow: none;
      }

      label {
        color: ${gui.style.foreground.focused};
        font-weight: bold;
      }

      frame > grid {
        margin: 0;
      }

      entry, passwordentry, button, combobox button {
        background: ${gui.style.background.focused};
        color: ${gui.style.foreground.focused};
        border: 1px solid ${gui.style.accent};
        border-radius: 4px;
        box-shadow: none;
      }

      entry:focus-within, passwordentry:focus-within, button:focus {
        border-color: ${gui.style.accentAlt};
        outline: none;
      }

      button.destructive-action {
        background: transparent;
        border-color: transparent;
      }

      button.destructive-action label {
        color: ${gui.style.foreground.focusedAlt};
      }

      infobar:not(.error) {
        opacity: 0;
      }

      infobar,
      infobar > revealer > box {
        background: ${gui.style.background.focused};
        border: none;
        border-radius: 4px;
        box-shadow: none;
      }

      infobar > revealer > box {
        border: 1px solid #7c7c7c;
      }

      infobar label {
        color: ${gui.style.foreground.focused};
      }

      /* errors, such as a wrong password */
      infobar.error > revealer > box {
        border-color: ${gui.style.urgent};
      }

      infobar.error label {
        color: ${gui.style.urgent};
      }
    '';
  };
}

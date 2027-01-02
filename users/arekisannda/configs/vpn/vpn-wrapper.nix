{
  lib,
  writeShellApplication,
  libnotify,
  curl,
  jq,
  networkmanager,
  gnugrep,
  procps,
  program,
  list-program,
  title,
  hint,
  signal ? null,
}:

writeShellApplication {
  name = "vpn";
  runtimeInputs = [
    program
    libnotify
    curl
    jq
    networkmanager
    gnugrep
    procps
  ];
  text = ''
    notify() {
      notify-send \
        --hint ${lib.escapeShellArg hint} \
        --transient \
        -- "$1" "$2"
    }

    connections() {
      nmcli -e no -g TYPE,ACTIVE,NAME connection show
    }

    active_vpns() {
      connections | grep -oP '^(wireguard|vpn):yes:\K.*'
    }

    online() {
      connections |
        grep -vE '^(loopback|wireguard|vpn|bridge|tun|dummy):' |
        grep -E '^[^:]+:yes:' >/dev/null
    }

    case "''${1:-}" in
      (list)
        shift
        exec ${lib.getExe list-program} "$@"
        ;;
      (ip)
        notify "$(active_vpns || echo "Not Secured")" \
          "$(curl -fsS --max-time 10 https://ip.me 2>&1)"$'\n'"$(${lib.getExe program} status 2>&1)"
        ;;
      (waybar)
        online || exit 1
        jq -cn --arg vpns "$(active_vpns)" '
          if $vpns == "" then
            { class: "insecure", alt: "insecure", tooltip: "Not Secured" }
          else
            { class: "secure", alt: "secure", tooltip: ("Connections:\n" + ($vpns | @html)) }
          end
        '
        ;;
      (on | off)
        if [ "$1" = "on" ]; then action=connect; else action=disconnect; fi
        shift
        code=0
        output=$(${lib.getExe program} "$action" "$@" 2>&1) || code=$?
        ${lib.optionalString (signal != null) "pkill -RTMIN+${toString signal} waybar || true"}
        notify ${lib.escapeShellArg title} "$output"
        exit "$code"
        ;;
      (*)
        exec ${lib.getExe program} "$@"
        ;;
    esac
  '';
}

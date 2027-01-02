{ pkgs, nixpkgs-unstable, ... }:

let
  signals = import ../waybar/signals.nix;
  protonvpn-list = (pkgs.callPackage ./protonvpn-list.nix { });
in
{
  home.packages = [
    (pkgs.callPackage ./vpn-wrapper.nix {
      title = "Proton VPN";
      hint = "string:synchronous:vpn";
      program = nixpkgs-unstable.proton-vpn-cli;
      list-program = protonvpn-list;
      signal = signals.custom-vpn;
    })
    nixpkgs-unstable.proton-vpn-cli
  ];
}

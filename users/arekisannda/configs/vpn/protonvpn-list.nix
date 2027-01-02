{ writers }:

writers.writePython3Bin "protonvpn-list" {
  flakeIgnore = [
    "E501"
    "W503"
  ];
} (builtins.readFile ./scripts/protonvpn-list.py)

{ lib, ... }:

{
  justfile = import ./justfile.nix { inherit lib; };
}

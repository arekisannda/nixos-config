{ lib, ... }:

{
  codegen = import ./codegen { inherit lib; };
  colors = import ./colors.nix;
  radix = import ./radix.nix;
  time = import ./time.nix;
}

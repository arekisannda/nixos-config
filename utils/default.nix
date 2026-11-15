attr:

{
  codegen = import ./codegen attr;
  colors = import ./colors.nix;
  modules = import ./modules.nix attr;
  radix = import ./radix.nix;
  time = import ./time.nix;
  users = import ./users.nix attr;
}

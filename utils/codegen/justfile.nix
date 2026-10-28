{ lib, ... }:

{
  settings ? { },
  variables ? { },
  recipes,
}:

let
  inherit (lib)
    concatStringsSep
    concatMapStringsSep
    mapAttrsToList
    optional
    optionalString
    splitString
    removeSuffix
    ;

  # set shell := ["bash", "-c"]   /   set dotenv-load
  renderSetting = name: v: if v == true then "set ${name}" else "set ${name} := ${builtins.toJSON v}";

  # name := "value"
  renderVar = name: v: "${name} := ${builtins.toJSON v}";

  indent =
    text:
    concatMapStringsSep "\n" (l: if l == "" then "" else "    " + l) (
      splitString "\n" (removeSuffix "\n" text)
    );

  renderRecipe =
    name: r0:
    let
      r = if builtins.isString r0 then { run = r0; } else r0;
      params = r.params or [ ];
      deps = r.deps or [ ];
      header =
        concatStringsSep " " ([ name ] ++ params)
        + ":"
        + optionalString (deps != [ ]) (" " + concatStringsSep " " deps);
    in
    concatStringsSep "\n" (
      optional (r ? doc) "# ${r.doc}"
      ++ map (a: "[${a}]") (r.attrs or [ ])
      ++ [
        header
        (indent r.run)
      ]
    );

  # just runs the FIRST recipe by default; Nix sorts keys A-Z,
  # so put "default" first explicitly.
  names = builtins.attrNames recipes;
  ordered = optional (recipes ? default) "default" ++ builtins.filter (n: n != "default") names;

in
concatStringsSep "\n\n" (
  builtins.filter (s: s != "") [
    (concatStringsSep "\n" (mapAttrsToList renderSetting settings))
    (concatStringsSep "\n" (mapAttrsToList renderVar variables))
    (concatMapStringsSep "\n\n" (n: renderRecipe n recipes.${n}) ordered)
  ]
)
+ "\n"

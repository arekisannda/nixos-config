{ pkgs, ... }:

let
  aspellWithDicts = pkgs.aspellWithDicts (
    dicts: with dicts; [
      en
      en-computers
      en-science
    ]
  );

  aspellWordlist =
    pkgs.runCommand "aspell-wordlist"
      {
        nativeBuildInputs = [ aspellWithDicts ];
      }
      ''
        for f in ${aspellWithDicts}/lib/aspell/*.rws; do
          aspell -l en --master="$f" dump master | aspell -l en expand
        done | tr ' ' '\n' | sed '/^\s*$/d' | sort -u > $out
      '';
in
{
  home.packages = with pkgs; [
    dict
    aspellWithDicts
  ];

  home.sessionVariables = {
    WORDLIST = "${aspellWordlist}";
  };
}

{ pkgs, ... }:

{
  services.dictd = {
    enable = true;
    DBs = with pkgs.dictdDBs; [
      wordnet
      wiktionary
      jpn2eng
      eng2jpn
    ];
  };
}

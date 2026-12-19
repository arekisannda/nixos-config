{
  pkgs,
  nixpkgs-emacs,
  custompkgs,
  lib,
  ...
}:

let
  packages = nixpkgs-emacs;
  inherit (packages) emacsPackagesFor callPackage;

  epkgs = emacsPackagesFor custompkgs.emacs;

  load-custom-packages = package: callPackage package { inherit epkgs; };

  # custom package structure:
  # <package-name> =
  #   (load-custom-packages (
  #     { epkgs }:
  #     epkgs.melpaBuild {
  #       pname, ename, version;
  #       src = fetchGit { };
  #       packageRequires = [ ];
  #     }
  #   )).overrideAttrs (previousAttrs: { });

  activities-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "activities";
      ename = "activities";
      version = "0.8.0";
      src = fetchGit {
        url = "ssh://git@github.com/alphapapa/activities.el.git";
        ref = "master";
        rev = "d735c0f2c714ac98248ee17d765bfa8310201d53";
      };
      packageRequires = [ epkgs.persist ];
    }
  );

  acp-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "acp";
      ename = "acp";
      version = "0.21.1";
      src = fetchGit {
        url = "ssh://git@github.com/xenodium/acp.el.git";
        ref = "v0.21.1";
        rev = "d88257acea098a4777366a42c177a27f0b2ca103";
      };
      packageRequires = [ ];
    }
  );

  agent-shell-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "agent-shell";
      ename = "agent-shell";
      version = "1.0.8";
      src = fetchGit {
        url = "ssh://git@github.com/xenodium/agent-shell.git";
        ref = "v1.0.8";
        rev = "439f06176ce7429fd29405fa7766b8fddaeecce7";
      };
      packageRequires = [
        shell-maker-latest
        acp-latest
      ];
    }
  );

  cape-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "cape";
      ename = "cape";
      version = "2.9.0";
      src = fetchGit {
        url = "ssh://git@github.com/minad/cape.git";
        ref = "2.9";
        rev = "f0135abaf95a22b9fb2c951751a5d0733ce61bbd";
      };
      packageRequires = [ epkgs.compat ];
    }
  );

  corfu-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "corfu";
      ename = "corfu";
      version = "2.14.0";
      src = fetchGit {
        url = "ssh://git@github.com/minad/corfu.git";
        ref = "2.14";
        rev = "75be36fe63e78c63ac71c32039ab07836bd532ac";
      };
      files = ''("*.el")'';
      packageRequires = [ epkgs.compat ];
    }
  );

  doom-themes-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "doom-themes";
      version = "2.3.1";
      src = fetchGit {
        url = "ssh://git@github.com/doomemacs/themes.git";
        ref = "master";
        rev = "a59202912ad55014e53a685eee6cd94130bdd4fd";
      };
      files = ''("*.el" "extensions/*.el" "themes/*.el")'';
      packageRequires = [ ];
    }
  );

  eglot-booster = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "eglot-booster";
      ename = "eglot-booster";
      version = "0.1.0";
      src = fetchGit {
        url = "ssh://git@github.com/jdtsmith/eglot-booster.git";
        ref = "main";
        rev = "cab7803c4f0adc7fff9da6680f90110674bb7a22";
      };
      packageRequires = [ ];
    }
  );

  excali-mode = load-custom-packages (
    { epkgs }:

    let
      excalidrawSrc = fetchGit {
        url = "ssh://git@github.com/excalidraw/excalidraw.git";
        ref = "v0.18.1";
        rev = "a2ec2889babf7d2295469c6d90ebe77fae57df84";
        shallow = true;
      };

      fontFamilies = [
        "Assistant"
        "Cascadia"
        "ComicShanns"
        "Excalifont"
        "Liberation"
        "Lilita"
        "Nunito"
        "Virgil"
        "Xiaolai"
      ];
    in
    epkgs.melpaBuild {
      pname = "excali";
      version = "0.2.0";
      src = fetchGit {
        url = "ssh://git@github.com/yibie/excali-mode.git";
        ref = "v0.2.0";
        rev = "98480be4ea08836155a052796de02dd49c03226e";
      };
      files = ''(:defaults "*.so" ("fonts" "fonts/*"))'';
      packageRequires = [ ];

      nativeBuildInputs = with nixpkgs-emacs; [
        pkg-config
        gcc
        woff2
      ];

      buildInputs = with nixpkgs-emacs; [
        cairo
        custompkgs.emacs
        fontconfig
        gdk-pixbuf
        librsvg
        libwebp
        pango
        zlib
      ];

      preBuild = ''
        mkdir -p fonts

        shopt -s nullglob   # globs that match nothing expand to nothing

        for fam in ${lib.concatStringsSep " " fontFamilies}; do
            src=${excalidrawSrc}/packages/excalidraw/fonts/$fam

            if [ ! -d "$src" ]; then
                echo "excali fonts: $fam not found upstream, skipping"
                continue
            fi

            install -D -m 444 "$src"/*.woff2 -t "fonts/$fam/"
            for f in fonts/$fam/*.woff2; do
                woff2_decompress "$f" && rm "$f"
            done
        done

        shopt -u nullglob
        make
      '';

      postPatch = ''
        substituteInPlace excali.el \
          --replace-fail '(emacs "32.0")' '(emacs "31.1")'
      '';
    }
  );

  exercism-dev = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "exercism";
      ename = "exercism";
      version = "0.1.0";
      src = fetchGit {
        url = "ssh://git@github.com/arekisannda/exercism.el.git";
        ref = "main";
        rev = "5dfc236cc440d7084a5ce5240438a8f253c18327";
      };
      packageRequires = [ ];
    }
  );

  gptel-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "gptel";
      ename = "gptel";
      version = "0.9.9";
      src = fetchGit {
        url = "ssh://git@github.com/karthink/gptel.git";
        ref = "v0.9.9.6";
        rev = "2b02618b2eba819b996eca7f71bf4dd4b91eb532";
      };
      packageRequires = [
        epkgs.compat
        epkgs.transient
      ];
    }
  );

  lazytab = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "lazytab";
      ename = "lazytab";
      version = "0.1.0";
      src = fetchGit {
        url = "ssh://git@github.com/karthink/lazytab.git";
        ref = "master";
        rev = "1cc4969c81cfa5ca87db598417c4193ada1470e4";
      };
      packageRequires = [ epkgs.cdlatex ];
    }
  );

  leetcode-dev = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "leetcode";
      ename = "leetcode";
      version = "0.1.28";
      src = fetchGit {
        url = "ssh://git@github.com/arekisannda/leetcode.el.git";
        ref = "feature/use-question-list-v2";
        rev = "65313d6144b8d15bb42b2ca8e11c7e21f284d6fe";
      };
      packageRequires = [
        epkgs.aio
        epkgs.log4e
        epkgs.s
        epkgs.persist
      ];
    }
  );

  org-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "org";
      version = "10.0.0";
      src = fetchGit {
        url = "https://git.savannah.gnu.org/git/emacs/org-mode.git";
        ref = "main";
        rev = "38e0eaeec4b1b3482be1afbf77373457bacd93f2";
        shallow = true;
      };
      files = ''("lisp/*.el" "lisp/org-version.el" "lisp/org-loaddefs.el" "etc")'';
      packageRequires = [ ];
    }
  );

  om-dash-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "om-dash";
      ename = "om-dash";
      version = "0.7.0";
      src = fetchGit {
        url = "ssh://git@github.com/arekisannda/om-dash.git";
        ref = "main";
        rev = "930ddbd7eb6e55748431e0bd70a5b7d52e5cf231";
      };
      files = ''("*.el")'';
      packageRequires = [
        epkgs.let-alist
        epkgs.org-ql
        epkgs.s
        epkgs.transient
        epkgs.ts
      ];
    }
  );

  phscroll-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "phscroll";
      ename = "phscroll";
      version = "0.0.1";
      src = fetchGit {
        url = "ssh://git@github.com/misohena/phscroll.git";
        ref = "master";
        rev = "bf7d159f9ecfdbcbdfb8ba1b6a54563ecf7b88df";
      };
      files = ''("*.el")'';
      packageRequires = [ ];
    }
  );

  remoto-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "remoto";
      ename = "remoto";
      version = "2.9.1";
      src = fetchGit {
        url = "ssh://git@github.com/agzam/remoto.el.git";
        ref = "2.9.1";
        rev = "3fccf0c0384f32108758323f1691f6dda3c164c9";
      };
      packageRequires = [
        epkgs.ghub
      ];
    }
  );

  scad-dbus = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "scad-dbus";
      ename = "scad-dbus";
      version = "0.1.0";
      src = fetchGit {
        url = "ssh://git@github.com/Lenbok/scad-dbus.git";
        ref = "v0.1";
        rev = "143768dc769f74e5c5c396a75529bb17202f9e1a";
      };
      packageRequires = [
        epkgs.scad-mode
        epkgs.hydra
      ];
    }
  );

  shell-maker-latest = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "shell-maker";
      ename = "shell-maker";
      version = "0.98.5";
      src = fetchGit {
        url = "ssh://git@github.com/xenodium/shell-maker.git";
        ref = "v0.98.5";
        rev = "20133f90d857350eb4861aac6195a3a4b7e901b7";
      };
      packageRequires = [ ];
    }
  );

  windex = load-custom-packages (
    { epkgs }:
    epkgs.melpaBuild {
      pname = "windex";
      version = "0.0.12";
      src = fetchGit {
        url = "ssh://git@github.com/arekisannda/emacs-windex.git";
        ref = "v0.0.12";
        rev = "4d5b058558a2d183c468f7aef0055aff4a63d75b";
      };
      packageRequires = [
        epkgs.posframe
      ];
    }
  );

  emacs = epkgs.overrideScope (
    _self: _super: rec {
      acp = acp-latest;
      activities = activities-latest;
      agent-shell = agent-shell-latest;
      cape = cape-latest;
      corfu = corfu-latest;
      doom-themes = doom-themes-latest;
      exercism = exercism-dev;
      gptel = gptel-latest;
      leetcode = leetcode-dev;
      om-dash = om-dash-latest;
      org = org-latest;
      phscroll = phscroll-latest;
      remoto = remoto-latest;
      shell-maker = shell-maker-latest;
    }
  );
in
{
  home.packages = [
    custompkgs.emacs.dev

    (emacs.emacsWithPackages (
      epkgs: with epkgs; [
        (treesit-grammars.with-grammars (
          _grammars: with pkgs.tree-sitter-grammars; [
            tree-sitter-bash
            tree-sitter-c
            tree-sitter-c-sharp
            tree-sitter-cmake
            tree-sitter-cpp
            tree-sitter-css
            tree-sitter-dockerfile
            tree-sitter-elisp
            tree-sitter-go
            tree-sitter-gomod
            tree-sitter-html
            tree-sitter-javascript
            tree-sitter-json
            tree-sitter-just
            tree-sitter-kotlin
            tree-sitter-latex
            tree-sitter-lua
            tree-sitter-make
            tree-sitter-markdown
            tree-sitter-markdown-inline
            tree-sitter-nix
            tree-sitter-python
            tree-sitter-rust
            tree-sitter-toml
            tree-sitter-tsx
            tree-sitter-typescript
            tree-sitter-typst
            tree-sitter-yaml
          ]
        ))

        doom-themes
        doom-modeline

        a
        ace-window
        activities
        affe
        agent-shell
        aio
        auctex
        cape
        casual
        cdlatex
        closql
        compat
        consult
        consult-dir
        consult-eglot
        corfu
        dape
        dashboard
        deferred
        detached
        devdocs
        diff-hl
        diminish
        editorconfig
        eglot-booster
        eldoc-box
        embark
        embark-consult
        emojify
        envrc
        ess
        evil
        evil-args
        evil-collection
        evil-lion
        evil-matchit
        evil-mc
        evil-nerd-commenter
        evil-surround
        excali-mode
        expreg
        flymake-clippy
        flymake-golangci
        flymake-ruff
        forge
        fringe-helper
        general
        ghostel
        ghub
        gnuplot
        gnuplot-mode
        go-mode
        google-translate
        gptel
        helpful
        hydra
        i3wm-config-mode
        ibuffer-project
        impatient-mode
        indent-bars
        just-ts-mode
        kotlin-mode
        kotlin-ts-mode
        latex-math-preview
        latex-preview-pane
        lazytab
        leetcode
        magit
        marginalia
        markdown-mode
        mermaid-mode
        meson-mode
        nerd-icons
        nerd-icons-corfu
        nix-mode
        nix-ts-mode
        no-littering
        ob-go
        ob-kotlin
        ob-mermaid
        ob-rust
        ob-typescript
        om-dash
        orderless
        org
        org-contrib
        org-download
        org-modern
        org-remark
        org-roam
        org-roam-ui
        org-super-agenda
        orgit-forge
        pdf-tools
        persist
        phscroll
        plantuml-mode
        posframe
        pr-review
        prettier-js
        rainbow-delimiters
        rainbow-mode
        remoto
        rfc-mode
        rmsbolt
        rust-mode
        scad-dbus
        scad-mode
        smartparens
        terraform-mode
        tmux-mode
        transient
        treemacs
        treemacs-evil
        treemacs-nerd-icons
        treemacs-tab-bar
        treesit-fold
        ts
        typescript-mode
        typst-ts-mode
        undo-fu
        uuidgen
        valign
        vertico
        vertico-posframe
        w3m
        windex
        writegood-mode
        writeroom-mode
        yasnippet
        yasnippet-capf
        yasnippet-snippets

      ]
    ))
  ];
}

# DO NOT EDIT. Local changes will be overwritten on the next update and will put
# this file out of sync with the template. Add project-specific recipes to the
# project’s justfile instead, or change the template upstream.
#
# Source:  github:arekisannda/templates (tools/just)
# Update:  just update

import? './base.just'

nix := require('nix')
fzf := require('fzf')

_flake_lock := justfile_directory() / "flake.lock"

_inputs_expr := replace('''
  let
    lock = builtins.fromJSON (builtins.readFile "@LOCK@");
    inputs = lock.nodes.root.inputs;
  in
    builtins.concatStringsSep "\n" (builtins.attrNames inputs)
''', "@LOCK@", _flake_lock)

_update-inputs-list:
    @{{ nix }} eval --raw --impure --expr {{ quote(_inputs_expr) }}

[doc('Update Nix flake inputs')]
[group('flake')]
[metadata('emacs', 'inputs', 'completion', 'completing-read-multiple', 'Update inputs: ')]
[metadata('emacs', 'inputs', 'completion-source', 'shell', 'just', 'nix::_update-inputs-list')]
update-inputs *inputs:
    #!/usr/bin/env bash

    set -euo pipefail

    if [ ! -f {{ quote(_flake_lock) }} ]; then
        echo "Unable to find flake"
        exit 1
    fi

    inputs={{ quote(inputs) }}

    if [[ -z $inputs ]]; then
        inputs=$({{ just }} nix::_update-inputs-list | {{ fzf }} --multi --prompt "Update inputs: ")
    fi

    {{ nix }} flake update ${inputs}

jq := require('jq')

_outdated_expr := '''
  let
    flake = builtins.getFlake (builtins.getEnv "FLAKE_REF");
    system = builtins.currentSystem;
    names = set: builtins.attrNames set;
    prefix = p: set: map (n: "${p}/${n}") (names set);

    # Home configs may be top-level or under legacyPackages.<system>
    homes = (flake.homeConfigurations or { })
      // (flake.legacyPackages.${system}.homeConfigurations or { });

    # Supports both homeConfigurations.<name> and homeConfigurations.<a>.<b>
    home = n:
      if homes.${n} ? activationPackage
      then [ "home/${n}" ]
      else prefix "home/${n}" homes.${n};
  in
    builtins.concatStringsSep "\n" (
      prefix "nixos" (flake.nixosConfigurations or { })
      ++ prefix "darwin" (flake.darwinConfigurations or { })
      ++ builtins.concatMap home (names homes)
      ++ prefix "shell" (flake.devShells.${system} or { })
      ++ (if (flake.packages.${system} or { }) != { } then [ "packages" ] else [ ])
    )
'''

_outdated-list:
    #!/usr/bin/env bash

    set -euo pipefail

    ref=$({{ nix }} flake metadata --no-warn-dirty --json {{ quote(justfile_directory()) }} | {{ jq }} -r .resolvedUrl)
    FLAKE_REF=$ref {{ nix }} eval --no-warn-dirty --raw --impure --expr {{ quote(_outdated_expr) }}

[doc('Show package updates available for flake targets')]
[group('flake')]
[metadata('emacs', 'targets', 'completion', 'completing-read-multiple', 'Check targets: ')]
[metadata('emacs', 'targets', 'completion-source', 'shell', 'just', 'nix::_outdated-list')]
outdated *targets:
    #!/usr/bin/env bash

    set -euo pipefail

    flake={{ quote(justfile_directory()) }}

    if [ ! -f {{ quote(_flake_lock) }} ]; then
        echo "Unable to find flake" >&2
        exit 1
    fi

    read -ra targets <<< {{ quote(targets) }}
    if [ ${#targets[@]} -eq 0 ]; then
        picked=$({{ just }} nix::_outdated-list | {{ fzf }} --multi --prompt "Check targets: ")
        mapfile -t targets <<< "$picked"
    fi

    system=$({{ nix }} eval --raw --impure --expr builtins.currentSystem)

    attr_of() {
        local name=${1#*/}
        case $1 in
            (nixos/*)  echo "nixosConfigurations.\"$name\".config.environment.systemPackages" ;;
            (darwin/*) echo "darwinConfigurations.\"$name\".config.environment.systemPackages" ;;
            (home/*)   echo "homeConfigurations.\"${name//\//\".\"}\".config.home.packages" ;;
            (shell/*)  echo "devShells.$system.\"$name\".nativeBuildInputs" ;;
            (packages) echo "packages.$system" ;;
            (*)        echo "Unknown target: $1" >&2; return 1 ;;
        esac
    }

    apply='x: map (p: let d = builtins.parseDrvName (p.name or "unknown"); in {
      name = p.pname or d.name; version = p.version or d.version; })
      (if builtins.isList x then x else builtins.attrValues x)'

    versions() {
        local attr=$1; shift
        {{ nix }} eval --no-warn-dirty --no-write-lock-file --json "$flake#$attr" --apply "$apply" "$@" |
            {{ jq }} -r '.[] | [.name, .version] | @tsv' | sort -u
    }

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT

    # Update every input in a temporary lock file, leaving flake.lock alone
    {{ nix }} flake update --no-warn-dirty --flake "$flake" --output-lock-file "$tmp/flake.lock"

    for target in "${targets[@]}"; do
        attr=$(attr_of "$target")
        echo "== $target"
        versions "$attr" > "$tmp/old"
        versions "$attr" --reference-lock-file "$tmp/flake.lock" > "$tmp/new"

        awk -F'\t' '
          { v = ($2 == "" ? "?" : $2); keys[$1] = 1 }
          FILENAME == ARGV[1] { if ($1 in a) a[$1] = a[$1] "," v; else a[$1] = v; next }
          { if ($1 in b) b[$1] = b[$1] "," v; else b[$1] = v }
          END {
            for (k in keys) {
              o = (k in a) ? a[k] : "-"
              n = (k in b) ? b[k] : "-"
              if (o != n) printf "%-32s %s -> %s\n", k, o, n
            }
          }' "$tmp/old" "$tmp/new" | sort > "$tmp/changes"

        if [ -s "$tmp/changes" ]; then
            cat "$tmp/changes"
        else
            echo "No version changes."
        fi
    done

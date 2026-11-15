import? '.just/base.just'

mod? nix '.just/nix.just'

_just_root_dir := justfile_directory()
_just_mod_dir := _just_root_dir / ".just"

nix := require('nix')

[confirm("Remove the existing module directory?")]
_remove-mod-dir:
    @rm -rf {{ quote(_just_mod_dir) }}

[doc('Update just modules')]
update:
    #!/usr/bin/env bash
    set -euo pipefail

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT

    {{ nix }} flake --refresh new -t github:arekisannda/templates#flake "$tmp/t"

    if [ -d {{ quote(_just_mod_dir) }} ]; then
        {{ just }} _remove-mod-dir
    fi

    cp -r "$tmp/t/.just" {{ quote(_just_mod_dir) }}
    chmod -R u+w {{ quote(_just_mod_dir) }}

nixos-rebuild := require('nixos-rebuild')
nix-collect-garbage := require('nix-collect-garbage')
nix-eval := nix + " eval --no-warn-dirty --raw"
fzf := require('fzf')

user := env('USER')
host := env('HOST', `cat /etc/hostname`)

[group('nixos')]
_rebuild-target-list:
    @basename -s .nix {{ _just_root_dir }}/hardware/*

[group('nixos')]
_get-target-hostname target:
    @{{ nix-eval }} .#nixosConfigurations.{{ target }}.config.networking.fqdn 2> /dev/null || echo -n {{ target }}

[group('nixos')]
_rebuild-target target dry:
    #!/usr/bin/env bash

    set -euo pipefail

    target={{ quote(target) }}

    if [ -z "$target" ]; then
        target=$({{ just }}  _rebuild-target-list | {{ fzf }} --prompt "Build target: ")
    elif [ ! -d hardware/$target ]; then
        echo "Invalid target: ${target}" >&2
        exit 1
    fi

    {{ nixos-rebuild }} --sudo {{ if dry == "true" { "dry-build" } else { "switch" } }} \
    --show-trace \
    --target-host "$({{ just }} _get-target-hostname ${target})" \
    --flake /etc/nixos#$target

[doc('Build target configurations')]
[group('nixos')]
[metadata('emacs', 'target', 'completion', 'completing-read', 'Build target: ')]
[metadata('emacs', 'target', 'completion-source', 'shell', 'just', '_rebuild-target-list')]
rebuild-target target="": (_rebuild-target target "false")

[doc('Test target build configurations')]
[group('nixos')]
[metadata('emacs', 'target', 'completion', 'completing-read', 'Build target: ')]
[metadata('emacs', 'target', 'completion-source', 'shell', 'just', '_rebuild-target-list')]
rebuild-target-test target="": (_rebuild-target target "true")

[group('nixos')]
_rebuild-nixos dry:
    {{ nixos-rebuild }} --sudo {{ if dry == "true" { "dry-build" } else { "switch" } }} --show-trace --flake /etc/nixos#{{ host }}

[doc('Build NixOS configurations')]
[group('nixos')]
rebuild-nixos: (_rebuild-nixos "false")

[doc('Test NixOS build Configurations')]
[group('nixos')]
rebuild-nixos-test: (_rebuild-nixos "true")

[group('nixos')]
_collect-garbage dry:
    @{{ nix-collect-garbage }} -d -v {{ if dry == "true" { "--dry-run" } else { "" } }}
    @sudo {{ nix-collect-garbage }} -d -v {{ if dry == "true" { "--dry-run" } else { "" } }}
    @sudo /run/current-system/bin/switch-to-configuration {{ if dry == "true" { "dry-activate" } else { "boot" } }}

[doc('Run garbage collection')]
[group('nixos')]
collect-garbage: (_collect-garbage "false")

[doc('Dry-run garbage collection')]
[group('nixos')]
collect-garbage-test: (_collect-garbage "true")

[group('home-manager')]
_rebuild-home dry:
    {{ nix }} {{ if dry == "true" { "build --dry-run" } else { "run" } }} --show-trace /etc/nixos#homeConfigurations.{{ user }}.{{ host }}.activationPackage

[doc('Build home configurations')]
[group('home-manager')]
rebuild-home: (_rebuild-home "false")

[doc('Test home build configurations')]
[group('home-manager')]
rebuild-home-test: (_rebuild-home "true")

[group('iso')]
_build-iso-list:
    @basename -s .nix {{ _just_root_dir }}/iso/*

[group('iso')]
_build-iso target dry:
    #!/usr/bin/env bash

    set -euo pipefail

    target={{ quote(target) }}

    if [ -z "$target" ]; then
        target=$({{ just }} _build-iso-list | {{ fzf }} --prompt "ISO target: ")
    elif [ ! -f iso/$target.nix ]; then
        echo "Invalid target: ${target}" >&2
        exit 1
    fi

    {{ nix }} build {{ if dry == "true" { "--dry-run" } else { "" } }} --show-trace /etc/nixos#images.$target -o "result/${target}"
    echo "{{ if dry == "true" { "Test build" } else { "Built" } }} ${target}"

[doc('Build ISO configurations')]
[group('iso')]
[metadata('emacs', 'target', 'completion', 'completing-read', 'ISO target:')]
[metadata('emacs', 'target', 'completion-source', 'shell', 'just', '_build-iso-list')]
build-iso target="": (_build-iso target "false")

[doc('Test ISO build configuration')]
[group('iso')]
[metadata('emacs', 'target', 'completion', 'completing-read', 'ISO target:')]
[metadata('emacs', 'target', 'completion-source', 'shell', 'just', '_build-iso-list')]
build-iso-test target="": (_build-iso target "true")

[doc('Run pre-commit')]
lint:
    @pre-commit run --all-files

#!/usr/bin/env bash
set -euo pipefail
ROOT="${BASH_SOURCE[0]%/*}"
[[ "$ROOT" == "${BASH_SOURCE[0]}" ]] && ROOT=.
ROOT="$(cd -- "$ROOT/.." && pwd -P)"
for file in "$ROOT/install.sh" "$ROOT/init.sh" "$ROOT/lib/"*.sh; do bash -n "$file"; done
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
HOME="$tmp/home"; mkdir -p "$HOME"
export HOME
printf '# user config sentinel\n' > "$HOME/.bashrc"
bash "$ROOT/install.sh"
grep -Fq 'user config sentinel' "$HOME/.bashrc"
grep -Fq 'TERMUX-COMMANDLINE-CONFIG' "$HOME/.bashrc"
source "$HOME/.termux-commandline-config/init.sh"
source "$HOME/.termux-commandline-config/init.sh"
[[ "$(tcc version)" == 'TCC 2.0.0' ]]
tcc detect | grep -q '^bash_version='
tcc adapt --show | grep -q '^export TCC_ENV_OS='
tcc adapt --apply
[[ -s "$HOME/.termux-commandline-config/environment.generated.sh" ]]
bash "$ROOT/install.sh" --uninstall
grep -Fq 'user config sentinel' "$HOME/.bashrc"
! grep -Fq 'TERMUX-COMMANDLINE-CONFIG' "$HOME/.bashrc"
printf 'All TCC tests passed.\n'

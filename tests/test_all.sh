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
[[ "$(tcc version)" == 'TCC 2.1.0' ]]
tcc detect | grep -q '^bash_version='
tcc detect | grep -q '^package_manager='
tcc adapt --show | grep -q '^export TCC_ENV_OS='
dict_search=$(tcc dict search grep)
[[ $dict_search == *'grep —'* ]]
dict_detail=$(tcc dict show chmod)
[[ $dict_detail == *'修改文件权限'* ]]
code_entries=$(tcc dict list 'Bash 代码')
[[ $code_entries == *'if 条件判断'* ]]
tcc adapt --apply
[[ -s "$HOME/.termux-commandline-config/environment.generated.sh" ]]
# A second apply must back up the existing generated profile.
tcc adapt --apply
compgen -G "$HOME/.termux-commandline-config/environment.generated.sh.bak.*" >/dev/null
tcc adapt --diff >/dev/null
# Restore must preserve the pre-restore current version too.
tcc adapt --restore
compgen -G "$HOME/.termux-commandline-config/environment.generated.sh.pre-restore.*" >/dev/null
# Simulate Termux markers and verify profile selection without Android packages.
TERMUX_VERSION=0.118 PREFIX="$HOME/com.termux/files/usr" tcc adapt --show | grep -q "TCC_PLATFORM=termux"
bash "$ROOT/install.sh" --uninstall
grep -Fq 'user config sentinel' "$HOME/.bashrc"
! grep -Fq 'TERMUX-COMMANDLINE-CONFIG' "$HOME/.bashrc"
printf 'All TCC tests passed.\n'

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

# Version must come from init.sh so a version bump cannot silently desync the test.
expected_ver=$(sed -n 's/^TCC_VERSION=//p' "$ROOT/init.sh")
[[ -n $expected_ver ]]
[[ "$(tcc version)" == "TCC ${expected_ver}" ]]

tcc_out=$(tcc detect)
[[ $tcc_out == *bash_version=* ]]
[[ $tcc_out == *package_manager=* ]]
tcc_out=$(tcc doctor)
[[ $tcc_out == *'Config directory: present'* ]]
tcc_out=$(tcc adapt --show)
[[ $tcc_out == *'export TCC_ENV_OS='* ]]

dict_search=$(tcc dict search grep)
[[ $dict_search == *'grep —'* ]]
dict_detail=$(tcc dict show chmod)
[[ $dict_detail == *'修改文件权限'* ]]
code_entries=$(tcc dict list 'Bash 代码')
[[ $code_entries == *'if 条件判断'* ]]

# Unknown ids and unknown commands must fail loudly instead of returning success.
if tcc dict show '不存在的词条'; then printf 'FAIL: unknown dict id returned 0\n' >&2; exit 1; fi
set +e; tcc no-such-command >/dev/null 2>&1; rc=$?; set -e
[[ $rc -eq 2 ]]

# Studio must resolve selected ids against the dictionary and assemble a script.
studio_out=$(printf 'pwd\nls\ndone\nno\n' | tcc studio)
[[ $studio_out == *'已加入：pwd'* ]]
[[ $studio_out == *'已加入：ls'* ]]
[[ $studio_out != *'编号不存在'* ]]
[[ $studio_out == *'语法检查：通过'* ]]
studio_file=$(compgen -G "$HOME/.termux-commandline-config/studio.*.sh" | head -n 1)
[[ -n $studio_file ]]
grep -qx 'pwd' "$studio_file"
grep -qx 'ls -lah' "$studio_file"
rm -f "$studio_file"
# Studio must never execute without both confirmation phrases.
[[ $studio_out != *'TCC 命令组装台（输入编号添加'*'已执行'* ]]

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
termux_profile=$(TERMUX_VERSION=0.118 PREFIX="$HOME/com.termux/files/usr" tcc adapt --show)
[[ $termux_profile == *'TCC_PLATFORM=termux'* ]]
bash "$ROOT/install.sh" --uninstall
grep -Fq 'user config sentinel' "$HOME/.bashrc"
! grep -Fq 'TERMUX-COMMANDLINE-CONFIG' "$HOME/.bashrc"
printf 'All TCC tests passed.\n'

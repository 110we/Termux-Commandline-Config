#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="${BASH_SOURCE[0]%/*}"
[[ "$ROOT_DIR" == "${BASH_SOURCE[0]}" ]] && ROOT_DIR=.
ROOT_DIR="$(cd -- "$ROOT_DIR" && pwd -P)"
TARGET="${HOME:?HOME is not set}/.termux-commandline-config"
MARKER='# >>> TERMUX-COMMANDLINE-CONFIG >>>'
END_MARKER='# <<< TERMUX-COMMANDLINE-CONFIG <<<'
BASHRC="${HOME}/.bashrc"

if [[ ${1:-} == --help || ${1:-} == -h ]]; then
  printf 'Usage: bash install.sh [--uninstall]\n'; exit 0
fi
if [[ ${1:-} == --uninstall ]]; then
  if [[ -f $BASHRC ]]; then
    tmp="$BASHRC.tcc.$$"
    awk -v start="$MARKER" -v end="$END_MARKER" '
      $0 == start {skip=1; next}
      $0 == end {skip=0; next}
      !skip {print}
    ' "$BASHRC" > "$tmp"
    cat "$tmp" > "$BASHRC"; rm -f "$tmp"
  fi
  rm -rf -- "$TARGET"
  printf 'TCC removed. Other .bashrc content was preserved.\n'
  exit 0
fi

[[ -d $ROOT_DIR/lib ]] || { printf 'Missing lib directory.\n' >&2; exit 1; }
for file in environment.sh adapt.sh commands.sh dictionary.sh; do
  [[ -f "$ROOT_DIR/lib/$file" ]] || { printf 'Missing module: %s\n' "$file" >&2; exit 1; }
done
mkdir -p "$TARGET/lib"
stage="$TARGET/.stage.$$"
mkdir -p "$stage/lib"
cp "$ROOT_DIR/init.sh" "$stage/init.sh"
cp "$ROOT_DIR/lib/"*.sh "$stage/lib/"
mv "$stage/init.sh" "$TARGET/init.sh"
for file in "$stage/lib/"*.sh; do mv "$file" "$TARGET/lib/${file##*/}"; done
rmdir "$stage/lib" "$stage"

if [[ ! -f $BASHRC ]] || ! grep -Fq "$MARKER" "$BASHRC"; then
  {
    printf '\n%s\n' "$MARKER"
    printf '[[ -r "${HOME}/.termux-commandline-config/init.sh" ]] && source "${HOME}/.termux-commandline-config/init.sh"\n'
    printf '%s\n' "$END_MARKER"
  } >> "$BASHRC"
fi
printf 'TCC installed in %s\n' "$TARGET"
printf 'Open a new Bash session, then run: tcc detect\n'

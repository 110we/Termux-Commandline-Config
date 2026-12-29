# TCC entry point. Safe to source repeatedly.
[[ ${TCC_INITIALIZED:-0} == 1 ]] && return 0
TCC_INITIALIZED=1
TCC_VERSION=2.1.0
TCC_CONFIG_DIR="${HOME}/.termux-commandline-config"
TCC_INSTALL_DIR="${BASH_SOURCE[0]%/*}"
[[ "$TCC_INSTALL_DIR" == "${BASH_SOURCE[0]}" ]] && TCC_INSTALL_DIR=.
TCC_INSTALL_DIR="$(cd -- "$TCC_INSTALL_DIR" && pwd -P)"
for _tcc_module in environment adapt dictionary commands; do
  if [[ -r "$TCC_INSTALL_DIR/lib/${_tcc_module}.sh" ]]; then
    source "$TCC_INSTALL_DIR/lib/${_tcc_module}.sh"
  fi
done
unset _tcc_module
if [[ -r "$TCC_CONFIG_DIR/environment.generated.sh" ]]; then
  source "$TCC_CONFIG_DIR/environment.generated.sh"
fi
tcc() { tcc_main "$@"; }

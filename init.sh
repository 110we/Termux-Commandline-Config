# TCC entry point. Safe to source repeatedly.
[[ ${TCC_INITIALIZED:-0} == 1 ]] && return 0
TCC_INITIALIZED=1
TCC_VERSION=2.0.0
TCC_CONFIG_DIR="${HOME}/.termux-commandline-config"
TCC_INSTALL_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
for _tcc_module in environment adapt commands; do
  if [[ -r "$TCC_INSTALL_DIR/lib/${_tcc_module}.sh" ]]; then
    # shellcheck source=/dev/null
    source "$TCC_INSTALL_DIR/lib/${_tcc_module}.sh"
  fi
done
unset _tcc_module
if [[ -r "$TCC_CONFIG_DIR/environment.generated.sh" ]]; then
  # shellcheck source=/dev/null
  source "$TCC_CONFIG_DIR/environment.generated.sh"
fi
tcc() { tcc_main "$@"; }

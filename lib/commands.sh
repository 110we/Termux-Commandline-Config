tcc_help() {
  cat <<'EOF'
Termux-Commandline-Config (TCC)
Usage:
  tcc help                 Show this help
  tcc detect               Detect current environment
  tcc adapt [--show]       Print environment-adapted shell code (default)
  tcc adapt --apply        Save generated code to the TCC config directory
  tcc doctor               Check runtime capabilities and config status
  tcc version              Show version
EOF
}

tcc_doctor() {
  tcc_detect_environment
  printf 'TCC doctor\n'
  printf '  Bash: %s\n' "$TCC_BASH_VERSION"
  printf '  Home writable: %s\n' "$TCC_CAN_WRITE_HOME"
  printf '  Termux: %s | Android: %s | root: %s\n' "$TCC_TERMUX" "$TCC_ANDROID" "$TCC_ROOT"
  printf '  Optional commands: getprop=%s pkg=%s git=%s curl=%s\n' "$TCC_HAS_GETPROP" "$TCC_HAS_PKG" "$TCC_HAS_GIT" "$TCC_HAS_CURL"
  if [[ -n ${TCC_CONFIG_DIR:-} && -d $TCC_CONFIG_DIR ]]; then
    printf '  Config directory: present\n'
  else
    printf '  Config directory: not installed\n'
  fi
  printf '  External runtime dependencies: none\n'
}

tcc_main() {
  local cmd=${1:-help}; shift || :
  case "$cmd" in
    help|-h|--help) tcc_help ;;
    detect) tcc_print_environment ;;
    adapt)
      case "${1:---show}" in
        --show) tcc_generate_profile ;;
        --apply)
          if [[ -z ${TCC_CONFIG_DIR:-} || ! -d $TCC_CONFIG_DIR || ! -w $TCC_CONFIG_DIR ]]; then
            printf 'TCC: configuration directory is unavailable or not writable.\n' >&2; return 1
          fi
          local target="$TCC_CONFIG_DIR/environment.generated.sh"
          local tmp="$target.tmp.$$"
          (umask 077; tcc_generate_profile > "$tmp") || { rm -f "$tmp"; return 1; }
          if [[ -e $target ]]; then
            cp "$target" "$target.bak" || { rm -f "$tmp"; return 1; }
          fi
          mv "$tmp" "$target" || { rm -f "$tmp"; return 1; }
          printf 'Generated profile saved: %s\n' "$target"
          printf 'It will be loaded by the next new shell. No existing profile was overwritten.\n'
          ;;
        *) printf 'Usage: tcc adapt [--show|--apply]\n' >&2; return 2 ;;
      esac
      ;;
    doctor) tcc_doctor ;;
    version) printf 'TCC %s\n' "${TCC_VERSION:-2.0.0}" ;;
    *) printf 'Unknown command: %s\n' "$cmd" >&2; tcc_help; return 2 ;;
  esac
}

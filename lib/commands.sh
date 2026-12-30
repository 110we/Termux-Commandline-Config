# shellcheck shell=bash
tcc_help() {
  cat <<'EOF'
Termux-Commandline-Config (TCC)
Usage:
  tcc help                    Show this help
  tcc detect                  Detect environment and available capabilities
  tcc doctor                  Check runtime and installation state
  tcc adapt [--show]          Print generated Bash adaptation code
  tcc adapt --diff            Compare generated code with installed profile
  tcc adapt --apply           Validate, back up, and save generated code
  tcc adapt --restore         Restore the most recent generated-profile backup
  tcc dict [list|search|show]  Search the Chinese command and code dictionary
  tcc studio                  Assemble commands, syntax-check, preview, and authorize execution
  tcc version                 Show version
EOF
}
tcc_doctor() {
  tcc_detect_environment
  printf 'TCC doctor\n  Bash: %s\n  OS/arch: %s/%s\n' "$TCC_BASH_VERSION" "$TCC_OS" "$TCC_ARCH"
  printf '  Termux/Android/root: %s/%s/%s\n' "$TCC_TERMUX" "$TCC_ANDROID" "$TCC_ROOT"
  printf '  HOME writable: %s | package manager: %s\n' "$TCC_CAN_WRITE_HOME" "$TCC_PACKAGE_MANAGER"
  printf '  Config directory: %s\n' "$([[ -d $TCC_CONFIG_DIR ]] && printf present || printf absent)"
  printf '  External runtime dependencies: none\n'
}
tcc_adapt_command() {
  local action=${1:---show}
  local target="$TCC_CONFIG_DIR/environment.generated.sh"
  case "$action" in
    --show) tcc_generate_profile ;;
    --diff)
      if [[ -f $target ]] && command -v diff >/dev/null 2>&1; then
        diff -u "$target" <(tcc_generate_profile) || [[ $? -eq 1 ]]
      else
        printf 'No comparable installed profile or diff utility; showing generated code.\n'
        tcc_generate_profile
      fi
      ;;
    --apply)
      [[ -d $TCC_CONFIG_DIR && -w $TCC_CONFIG_DIR ]] || { printf 'TCC: config directory unavailable or not writable.\n' >&2; return 1; }
      local stamp tmp backup
      stamp=$(date +%Y%m%d%H%M%S 2>/dev/null) || stamp=unknown
      tmp="$target.tmp.$$"
      backup="$target.bak.$stamp.$$"
      (umask 077; tcc_generate_profile > "$tmp") || { rm -f "$tmp"; return 1; }
      if ! bash -n "$tmp"; then printf 'Generated code failed syntax validation; not applied.\n' >&2; rm -f "$tmp"; return 1; fi
      if [[ -e $target ]]; then cp -p "$target" "$backup" || { rm -f "$tmp"; return 1; }; fi
      mv "$tmp" "$target" || { rm -f "$tmp"; return 1; }
      printf 'Validated profile saved: %s\n' "$target"
      [[ -e $backup ]] && printf 'Previous profile backup: %s\n' "$backup"
      printf 'No existing shell startup file was changed.\n'
      ;;
    --restore)
      [[ -d $TCC_CONFIG_DIR && -w $TCC_CONFIG_DIR ]] || { printf 'TCC: config directory unavailable or not writable.\n' >&2; return 1; }
      local backups=( "$target".bak.* )
      local latest='' item stamp
      for item in "${backups[@]}"; do [[ -f $item ]] && latest=$item; done
      [[ -n $latest ]] || { printf 'No profile backup exists.\n' >&2; return 1; }
      stamp=$(date +%Y%m%d%H%M%S 2>/dev/null) || stamp=unknown
      cp -p "$target" "$target.pre-restore.$stamp.$$" 2>/dev/null || :
      cp -p "$latest" "$target" || return 1
      printf 'Restored profile from: %s\n' "$latest"
      ;;
    *) printf 'Usage: tcc adapt [--show|--diff|--apply|--restore]\n' >&2; return 2 ;;
  esac
}
tcc_main() {
  local cmd=${1:-help}; shift || :
  case "$cmd" in
    help|-h|--help) tcc_help ;;
    detect) tcc_print_environment ;;
    adapt) tcc_adapt_command "${1:---show}" ;;
    doctor) tcc_doctor ;;
    dict) tcc_dict_command "$@" ;;
    studio) tcc_studio ;;
    version) printf 'TCC %s\n' "${TCC_VERSION:-2.1.1}" ;;
    *) printf 'Unknown command: %s\n' "$cmd" >&2; tcc_help; return 2 ;;
  esac
}

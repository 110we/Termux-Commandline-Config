# Environment discovery. Bash builtins are preferred; external probes are optional.
tcc_detect_environment() {
  TCC_OS=unknown TCC_KERNEL=unknown TCC_ARCH=unknown TCC_SHELL=bash
  TCC_BASH_VERSION=${BASH_VERSION:-unknown}
  TCC_PREFIX=${PREFIX:-}
  TCC_HOME=${HOME:-}
  TCC_TERMUX=no TCC_ANDROID=no TCC_ROOT=no
  TCC_TERMUX_VERSION=${TERMUX_VERSION:-unknown}
  TCC_TERMUX_API_LEVEL=${TERMUX_API_LEVEL:-unknown}
  TCC_HAS_GETPROP=no TCC_HAS_PKG=no TCC_HAS_GIT=no TCC_HAS_CURL=no
  case "${OSTYPE:-}" in linux*) TCC_OS=linux;; darwin*) TCC_OS=macos;; bsd*) TCC_OS=bsd;; esac
  if [[ -r /system/build.prop || -n ${ANDROID_ROOT:-} || -n ${ANDROID_DATA:-} ]]; then TCC_ANDROID=yes; fi
  if [[ -n ${TERMUX_VERSION:-} || ${PREFIX:-} == *com.termux* || ${HOME:-} == *com.termux* ]]; then TCC_TERMUX=yes; TCC_ANDROID=yes; fi
  if [[ $EUID -eq 0 ]]; then TCC_ROOT=yes; fi
  if [[ -r /proc/sys/kernel/ostype ]]; then
    IFS= read -r TCC_KERNEL < /proc/sys/kernel/ostype || :
  fi
  if [[ -r /proc/sys/kernel/hostname ]]; then :; fi
  if [[ -n ${MACHTYPE:-} ]]; then TCC_ARCH=$MACHTYPE
  elif [[ -n ${HOSTTYPE:-} ]]; then TCC_ARCH=$HOSTTYPE
  fi
  if [[ -n ${PREFIX:-} && -d $PREFIX ]]; then :; fi
  command -v getprop >/dev/null 2>&1 && TCC_HAS_GETPROP=yes
  command -v pkg >/dev/null 2>&1 && TCC_HAS_PKG=yes
  command -v git >/dev/null 2>&1 && TCC_HAS_GIT=yes
  command -v curl >/dev/null 2>&1 && TCC_HAS_CURL=yes
  if [[ $TCC_HAS_GETPROP == yes ]]; then
    local api
    api=$(getprop ro.build.version.sdk 2>/dev/null) || api=
    [[ -n $api ]] && TCC_ANDROID_API=$api || TCC_ANDROID_API=unknown
    local device
    device=$(getprop ro.product.device 2>/dev/null) || device=
    TCC_ANDROID_DEVICE=${device:-unknown}
  else
    TCC_ANDROID_API=unknown TCC_ANDROID_DEVICE=unknown
  fi
  TCC_CAN_WRITE_HOME=no
  if [[ -n $TCC_HOME && -d $TCC_HOME && -w $TCC_HOME ]]; then TCC_CAN_WRITE_HOME=yes; fi
  TCC_HAS_PROC=no
  [[ -r /proc/self/status ]] && TCC_HAS_PROC=yes
}

tcc_print_environment() {
  tcc_detect_environment
  printf '%s\n' \
    "os=$TCC_OS" "kernel=$TCC_KERNEL" "architecture=$TCC_ARCH" \
    "shell=$TCC_SHELL" "bash_version=$TCC_BASH_VERSION" \
    "termux=$TCC_TERMUX" "android=$TCC_ANDROID" \
    "termux_version=$TCC_TERMUX_VERSION" "android_api=$TCC_ANDROID_API" \
    "android_device=$TCC_ANDROID_DEVICE" "prefix=$TCC_PREFIX" \
    "home_writable=$TCC_CAN_WRITE_HOME" "root=$TCC_ROOT" \
    "proc_available=$TCC_HAS_PROC" "getprop=$TCC_HAS_GETPROP" \
    "pkg=$TCC_HAS_PKG" "git=$TCC_HAS_GIT" "curl=$TCC_HAS_CURL"
}

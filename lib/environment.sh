# shellcheck shell=bash
# Environment discovery. Bash builtins first; optional probes are never installed.
tcc_detect_environment() {
  TCC_OS=unknown TCC_KERNEL=unknown TCC_ARCH=unknown TCC_SHELL=bash
  TCC_BASH_VERSION=${BASH_VERSION:-unknown}
  TCC_PREFIX=${PREFIX:-}
  TCC_HOME=${HOME:-}
  TCC_TERMUX=no TCC_ANDROID=no TCC_ROOT=no
  TCC_TERMUX_VERSION=${TERMUX_VERSION:-unknown}
  TCC_ANDROID_API=unknown TCC_ANDROID_DEVICE=unknown
  TCC_HAS_GETPROP=no TCC_HAS_PKG=no TCC_HAS_GIT=no TCC_HAS_CURL=no
  TCC_HAS_AWK=no TCC_HAS_SED=no TCC_HAS_GREP=no TCC_HAS_FIND=no
  TCC_HAS_TAR=no TCC_HAS_GZIP=no TCC_HAS_OPENSSL=no TCC_HAS_SHA256=no
  TCC_HAS_PROC=no TCC_CAN_WRITE_HOME=no TCC_PACKAGE_MANAGER=none

  local uname_s='' uname_m='' probe=''
  if command -v uname >/dev/null 2>&1; then
    uname_s=$(uname -s 2>/dev/null) || uname_s=
    uname_m=$(uname -m 2>/dev/null) || uname_m=
  fi
  case "$uname_s" in
    Linux*) TCC_OS=linux ;;
    Darwin*) TCC_OS=macos ;;
    FreeBSD*|OpenBSD*|NetBSD*) TCC_OS=bsd ;;
    *) case "${OSTYPE:-}" in linux*) TCC_OS=linux;; darwin*) TCC_OS=macos;; esac ;;
  esac
  TCC_KERNEL=${uname_s:-unknown}
  TCC_ARCH=${uname_m:-${MACHTYPE:-${HOSTTYPE:-unknown}}}

  if [[ -r /system/build.prop || -n ${ANDROID_ROOT:-} || -n ${ANDROID_DATA:-} ]]; then TCC_ANDROID=yes; fi
  if [[ -n ${TERMUX_VERSION:-} || ${PREFIX:-} == *com.termux* || ${HOME:-} == *com.termux* ]]; then
    TCC_TERMUX=yes; TCC_ANDROID=yes
  fi
  [[ ${EUID:-1} -eq 0 ]] && TCC_ROOT=yes
  [[ -r /proc/self/status ]] && TCC_HAS_PROC=yes
  [[ -n $TCC_HOME && -d $TCC_HOME && -w $TCC_HOME ]] && TCC_CAN_WRITE_HOME=yes

  command -v getprop >/dev/null 2>&1 && TCC_HAS_GETPROP=yes
  command -v pkg >/dev/null 2>&1 && TCC_HAS_PKG=yes
  command -v git >/dev/null 2>&1 && TCC_HAS_GIT=yes
  command -v curl >/dev/null 2>&1 && TCC_HAS_CURL=yes
  command -v awk >/dev/null 2>&1 && TCC_HAS_AWK=yes
  command -v sed >/dev/null 2>&1 && TCC_HAS_SED=yes
  command -v grep >/dev/null 2>&1 && TCC_HAS_GREP=yes
  command -v find >/dev/null 2>&1 && TCC_HAS_FIND=yes
  command -v tar >/dev/null 2>&1 && TCC_HAS_TAR=yes
  command -v gzip >/dev/null 2>&1 && TCC_HAS_GZIP=yes
  command -v openssl >/dev/null 2>&1 && TCC_HAS_OPENSSL=yes
  if command -v sha256sum >/dev/null 2>&1 || command -v shasum >/dev/null 2>&1; then TCC_HAS_SHA256=yes; fi

  if [[ $TCC_HAS_PKG == yes ]]; then TCC_PACKAGE_MANAGER=pkg
  elif command -v apt-get >/dev/null 2>&1; then TCC_PACKAGE_MANAGER=apt
  elif command -v dnf >/dev/null 2>&1; then TCC_PACKAGE_MANAGER=dnf
  elif command -v pacman >/dev/null 2>&1; then TCC_PACKAGE_MANAGER=pacman
  elif command -v brew >/dev/null 2>&1; then TCC_PACKAGE_MANAGER=brew
  fi

  if [[ $TCC_HAS_GETPROP == yes ]]; then
    probe=$(getprop ro.build.version.sdk 2>/dev/null) || probe=
    [[ -n $probe ]] && TCC_ANDROID_API=$probe
    probe=$(getprop ro.product.device 2>/dev/null) || probe=
    [[ -n $probe ]] && TCC_ANDROID_DEVICE=$probe
  fi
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
    "proc_available=$TCC_HAS_PROC" "package_manager=$TCC_PACKAGE_MANAGER" \
    "getprop=$TCC_HAS_GETPROP" "pkg=$TCC_HAS_PKG" "git=$TCC_HAS_GIT" \
    "curl=$TCC_HAS_CURL" "awk=$TCC_HAS_AWK" "sed=$TCC_HAS_SED" \
    "grep=$TCC_HAS_GREP" "find=$TCC_HAS_FIND" "tar=$TCC_HAS_TAR" \
    "gzip=$TCC_HAS_GZIP" "openssl=$TCC_HAS_OPENSSL" "sha256=$TCC_HAS_SHA256"
}

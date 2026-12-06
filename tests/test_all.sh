#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_HOME="$(mktemp -d)"
trap 'rm -rf "$TMP_HOME"' EXIT

echo "[1/4] Checking Bash syntax..."
bash -n "${REPO_DIR}/.bashrc"
bash -n "${REPO_DIR}/tool.sh"
bash -n "${REPO_DIR}/install.sh"

echo "[2/4] Testing install.sh (with backup)..."
echo "# original bashrc" > "${TMP_HOME}/.bashrc"
HOME="$TMP_HOME" bash "${REPO_DIR}/install.sh"
test -f "${TMP_HOME}/.bashrc"
test -f "${TMP_HOME}/.termux_tool/tool.sh"
ls "${TMP_HOME}/.termux_config_backups"/.bashrc.* >/dev/null

echo "[3/4] Testing tool.sh explain function..."
HOME="$TMP_HOME" bash -c '
  source "$HOME/.termux_tool/tool.sh"
  out=$(explain "No such file or directory")
  echo "$out" | grep -q "文件或目录不存在"
'

echo "[4/4] Testing install.sh --uninstall..."
HOME="$TMP_HOME" bash "${REPO_DIR}/install.sh" --uninstall
test ! -d "${TMP_HOME}/.termux_tool"
grep -q "# original bashrc" "${TMP_HOME}/.bashrc"

echo "ALL TESTS PASSED"

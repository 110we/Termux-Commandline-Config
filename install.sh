#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_BASHRC="${HOME}/.bashrc"
BACKUP_DIR="${HOME}/.termux_config_backups"
INSTALL_TOOL=1
UNINSTALL=0

usage() {
  cat <<'EOF'
用法: bash install.sh [选项]

选项:
  --no-tool     仅安装 .bashrc，不安装 tool.sh 智能工具箱
  --uninstall   卸载配置并尝试从最近一次备份恢复 ~/.bashrc
  -h, --help    显示帮助信息
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-tool)
      INSTALL_TOOL=0
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "未知选项: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "$UNINSTALL" -eq 1 ]]; then
  if [[ -d "${HOME}/.termux_tool" ]]; then
    rm -rf "${HOME}/.termux_tool"
    echo "[OK] 已移除 ${HOME}/.termux_tool"
  fi
  if [[ -d "$BACKUP_DIR" ]]; then
    latest_backup="$(ls -1t "${BACKUP_DIR}"/.bashrc.* 2>/dev/null | head -n 1 || true)"
    if [[ -n "$latest_backup" && -f "$latest_backup" ]]; then
      cp "$latest_backup" "$TARGET_BASHRC"
      echo "[OK] 已从备份恢复: $latest_backup -> $TARGET_BASHRC"
    else
      echo "[WARN] 未找到 ~/.bashrc 备份文件，跳过恢复"
    fi
  else
    echo "[WARN] 备份目录不存在，跳过恢复"
  fi
  exit 0
fi

if [[ ! -f "${SCRIPT_DIR}/.bashrc" ]]; then
  echo "[ERR] 未找到 ${SCRIPT_DIR}/.bashrc" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"
if [[ -f "$TARGET_BASHRC" ]]; then
  ts="$(date +%Y%m%d_%H%M%S)"
  backup_file="${BACKUP_DIR}/.bashrc.${ts}"
  cp "$TARGET_BASHRC" "$backup_file"
  echo "[OK] 已备份原配置到: $backup_file"
fi

cp "${SCRIPT_DIR}/.bashrc" "$TARGET_BASHRC"
echo "[OK] 已安装 .bashrc -> $TARGET_BASHRC"

if [[ "$INSTALL_TOOL" -eq 1 && -f "${SCRIPT_DIR}/tool.sh" ]]; then
  bash "${SCRIPT_DIR}/tool.sh"
  echo "[OK] 已安装 tool.sh 智能工具箱"
fi

echo "[DONE] 安装完成，请运行: source ~/.bashrc"

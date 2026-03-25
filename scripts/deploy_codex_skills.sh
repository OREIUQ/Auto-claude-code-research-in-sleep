#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SOURCE_ROOT="${REPO_ROOT}/skills/skills-codex"
TARGET_ROOT="/home/hyw/.codex/skills"
DRY_RUN=0

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=1
fi

if [[ ! -d "${SOURCE_ROOT}" ]]; then
  echo "错误：找不到源目录 ${SOURCE_ROOT}"
  exit 1
fi

if ! command -v rsync >/dev/null 2>&1; then
  echo "错误：系统里没有 rsync，无法执行同步。"
  exit 1
fi

mkdir -p "${TARGET_ROOT}"

mapfile -t SKILL_DIRS < <(find "${SOURCE_ROOT}" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)

if [[ "${#SKILL_DIRS[@]}" -eq 0 ]]; then
  echo "错误：${SOURCE_ROOT} 里没有找到任何 skill 目录。"
  exit 1
fi

echo "将要执行的操作："
echo "- 源目录：${SOURCE_ROOT}"
echo "- 目标目录：${TARGET_ROOT}"
echo "- 同步方式：逐个 skill 执行 rsync -a --delete"
echo "- 受管理 skill 数量：${#SKILL_DIRS[@]}"
echo
echo "风险说明："
echo "- 只会覆盖 ARIS 管理的同名 skill 目录"
echo "- 只会删除这些受管理 skill 目录内部的多余文件"
echo "- 不会删除 ~/.codex/skills/ 下的其他非 ARIS skill"
echo

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "当前为预演模式，不会真正写入文件。"
  for skill in "${SKILL_DIRS[@]}"; do
    echo
    echo "=== ${skill} ==="
    mkdir -p "${TARGET_ROOT}/${skill}"
    rsync -avhn --delete "${SOURCE_ROOT}/${skill}/" "${TARGET_ROOT}/${skill}/"
  done
  exit 0
fi

if [[ "${1:-}" != "--yes" ]]; then
  read -r -p "如果确认部署，请输入 DEPLOY： " CONFIRM
  if [[ "${CONFIRM}" != "DEPLOY" ]]; then
    echo "已取消部署。"
    exit 0
  fi
fi

for skill in "${SKILL_DIRS[@]}"; do
  mkdir -p "${TARGET_ROOT}/${skill}"
  rsync -a --delete "${SOURCE_ROOT}/${skill}/" "${TARGET_ROOT}/${skill}/"
done

echo "部署完成。"
echo "已同步 ${#SKILL_DIRS[@]} 个 ARIS 管理的 skill 到 ${TARGET_ROOT}。"

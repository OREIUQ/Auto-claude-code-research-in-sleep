#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SOURCE_ROOT="${REPO_ROOT}/skills/skills-codex"
GLOBAL_ROOT="/home/hyw/.codex/skills"
DRY_RUN=1

if [[ "${1:-}" == "--yes" ]]; then
  DRY_RUN=0
fi

if [[ ! -d "${SOURCE_ROOT}" ]]; then
  echo "错误：找不到源目录 ${SOURCE_ROOT}"
  exit 1
fi

if [[ ! -d "${GLOBAL_ROOT}" ]]; then
  echo "错误：找不到全局目录 ${GLOBAL_ROOT}"
  exit 1
fi

if [[ -n "$(git -C "${REPO_ROOT}" status --porcelain -- skills/skills-codex)" ]]; then
  echo "错误：skills/skills-codex 下已有未提交改动。请先提交或暂存后再导入。"
  exit 1
fi

mapfile -t SKILL_DIRS < <(find "${SOURCE_ROOT}" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
mapfile -t CHANGED_DIRS < <(
  for skill in "${SKILL_DIRS[@]}"; do
    src="${SOURCE_ROOT}/${skill}"
    dst="${GLOBAL_ROOT}/${skill}"
    if [[ -d "${dst}" ]] && ! diff -qr "${src}" "${dst}" >/dev/null; then
      printf '%s\n' "${skill}"
    fi
  done
)

if [[ "${#CHANGED_DIRS[@]}" -eq 0 ]]; then
  echo "没有发现需要从全局目录导入的 ARIS skill 差异。"
  exit 0
fi

echo "将要从全局目录导回仓库的 skill："
printf ' - %s\n' "${CHANGED_DIRS[@]}"
echo
echo "说明："
echo "- 只会处理 ARIS 管理的 skill 目录"
echo "- 导入方向：~/.codex/skills/<skill> -> ${SOURCE_ROOT}/<skill>"
echo "- 这是把你以前直接改在运行目录里的内容迁回源码仓库"
echo

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "当前为预演模式，不会真正写入文件。"
  for skill in "${CHANGED_DIRS[@]}"; do
    echo
    echo "=== ${skill} ==="
    diff -u "${SOURCE_ROOT}/${skill}/SKILL.md" "${GLOBAL_ROOT}/${skill}/SKILL.md" | sed -n '1,80p' || true
  done
  echo
  echo "确认无误后执行："
  echo "  ${REPO_ROOT}/scripts/import_global_codex_skill_changes.sh --yes"
  exit 0
fi

for skill in "${CHANGED_DIRS[@]}"; do
  rsync -a --delete "${GLOBAL_ROOT}/${skill}/" "${SOURCE_ROOT}/${skill}/"
done

echo "导入完成。"
echo "建议现在执行："
echo "  git -C ${REPO_ROOT} status"
echo "  git -C ${REPO_ROOT} diff -- skills/skills-codex"

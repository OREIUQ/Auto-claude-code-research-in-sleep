#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SOURCE_ROOT="${REPO_ROOT}/skills/skills-codex"
GLOBAL_ROOT="/home/hyw/.codex/skills"

if [[ ! -d "${SOURCE_ROOT}" ]]; then
  echo "错误：找不到源目录 ${SOURCE_ROOT}"
  exit 1
fi

if [[ ! -d "${GLOBAL_ROOT}" ]]; then
  echo "错误：找不到全局目录 ${GLOBAL_ROOT}"
  exit 1
fi

mapfile -t SKILL_DIRS < <(find "${SOURCE_ROOT}" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)

changed=0
missing=0

echo "审计范围："
echo "- 仓库源码：${SOURCE_ROOT}"
echo "- 全局运行目录：${GLOBAL_ROOT}"
echo

for skill in "${SKILL_DIRS[@]}"; do
  src="${SOURCE_ROOT}/${skill}"
  dst="${GLOBAL_ROOT}/${skill}"

  if [[ ! -d "${dst}" ]]; then
    echo "[missing] ${skill}: 全局目录不存在该 skill"
    missing=$((missing + 1))
    continue
  fi

  if ! diff -qr "${src}" "${dst}" >/dev/null; then
    echo "[changed] ${skill}"
    while IFS= read -r line; do
      echo "  ${line}"
    done < <(diff -qr "${src}" "${dst}" || true)
    changed=$((changed + 1))
  fi
done

echo
echo "审计完成。"
echo "- 发生差异的 skill：${changed}"
echo "- 全局目录缺失的 skill：${missing}"

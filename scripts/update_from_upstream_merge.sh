#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

cd "${REPO_ROOT}"

die() {
  echo "错误：$*" >&2
  exit 1
}

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  die "当前目录不是 Git 仓库。"
fi

if ! git remote get-url upstream >/dev/null 2>&1; then
  die "没有配置 upstream remote。"
fi

if ! git show-ref --verify --quiet refs/heads/main; then
  die "本地没有 main 分支。"
fi

if ! git show-ref --verify --quiet refs/heads/codex-custom; then
  die "本地没有 codex-custom 分支。"
fi

if [[ -n "$(git status --porcelain)" ]]; then
  die "当前工作区有未提交改动。请先提交或暂存这些改动，再执行更新脚本。"
fi

if ! git config user.name >/dev/null 2>&1 && ! git config --global user.name >/dev/null 2>&1; then
  die "没有配置 git user.name。请先执行：git config --global user.name \"Your Name\""
fi

if ! git config user.email >/dev/null 2>&1 && ! git config --global user.email >/dev/null 2>&1; then
  die "没有配置 git user.email。请先执行：git config --global user.email \"you@example.com\""
fi

echo "将要执行的操作："
echo "1. fetch upstream"
echo "2. 切到 main，并用 upstream/main 快进更新 main"
echo "3. 切到 codex-custom，并把 main merge 进去"
echo
echo "说明："
echo "- 如果 main 和 codex-custom 没有冲突，这一步会自动完成"
echo "- 如果同一段内容同时被你和上游修改，merge 会停下来等你手工解决"
echo "- 这个脚本不会自动 push 到 GitHub，也不会自动部署到 ~/.codex/skills/"
echo

if [[ "${1:-}" != "--yes" ]]; then
  read -r -p "如果确认继续，请输入 MERGE： " CONFIRM
  if [[ "${CONFIRM}" != "MERGE" ]]; then
    echo "已取消更新。"
    exit 0
  fi
fi

CURRENT_BRANCH="$(git branch --show-current)"

git fetch upstream

git switch main
git merge --ff-only upstream/main

git switch codex-custom
git merge main

echo
echo "更新完成。"
echo "- 本地 main 已同步到 upstream/main"
echo "- codex-custom 已合并 main"
echo
echo "建议你接下来执行："
echo "  git status"
echo "  git log --oneline --graph -n 10"
echo
echo "确认无误后，如需推送："
echo "  git push origin main"
echo "  git push -u origin codex-custom"
echo
echo "如需发布到 Codex 运行目录："
echo "  ${REPO_ROOT}/scripts/deploy_codex_skills.sh"
echo

if [[ -n "${CURRENT_BRANCH}" && "${CURRENT_BRANCH}" != "codex-custom" ]]; then
  echo "提示：脚本开始前你所在分支是 ${CURRENT_BRANCH}，现在停留在 codex-custom 方便你继续检查。"
fi

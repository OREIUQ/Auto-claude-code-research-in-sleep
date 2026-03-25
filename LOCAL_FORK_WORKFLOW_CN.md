# ARIS Fork 本地维护说明

这个仓库用于长期维护你自己的 ARIS fork。

## 当前工作区角色

- 工作仓库：`/home/hyw/ARIS-hyw/aris-custom`
- 上游参考克隆：`/home/hyw/ARIS-hyw/external/Auto-claude-code-research-in-sleep`
- 运行目录：`/home/hyw/.codex/skills/`

请把 `~/.codex/skills/` 视为发布目录，不要直接在里面长期手改。
如果以前已经直接改过，现在优先运行审计和回迁脚本，把那些改动迁回源码仓库。

## 这四个名字分别代表什么

- `origin`
  你的 GitHub fork 远端。
- `upstream`
  官方 ARIS 仓库远端。
- `main`
  尽量贴近上游，不放长期私改。
- `codex-custom`
  你的长期定制分支，平时主要在这里工作。

## 推荐工作方式

1. 修改 skill 时，只在 `codex-custom` 上改。
2. 每改完一轮就提交一次，不要长期堆未提交改动。
3. 官方有更新时，先执行 `scripts/update_from_upstream_merge.sh`。
4. 检查结果没问题后，再决定是否 `git push origin main` / `git push origin codex-custom`。
5. 需要让 Codex 立即使用新技能时，再执行 `scripts/deploy_codex_skills.sh`。

## 这些脚本分别做什么

- `scripts/update_from_upstream_merge.sh`
  - `fetch upstream`
  - 用 `upstream/main` 快进更新本地 `main`
  - 切回 `codex-custom`，把 `main` merge 进去
- `scripts/deploy_codex_skills.sh`
  - 逐个把 `skills/skills-codex/<skill>/` 同步到 `~/.codex/skills/<skill>/`
  - 只管理 ARIS 对应的 skill，不会删除全局目录里的其他非 ARIS skill
- `scripts/audit_global_codex_skill_changes.sh`
  - 检查当前全局运行目录和仓库源码哪些 ARIS skill 已经不一致
- `scripts/import_global_codex_skill_changes.sh`
  - 把你以前直接改在 `~/.codex/skills/` 里的 ARIS skill 回迁到源码仓库

## 已启用的 Git 辅助设置

这个仓库已经启用：

- `rerere.enabled=true`
- `merge.conflictStyle=zdiff3`

这能让重复冲突更容易处理，也能让冲突上下文更清楚。

## 你现在最该记住的一点

长期维护时，只保留这一套流程：

`fork -> upstream -> main -> codex-custom -> deploy`

不要再混用旧的全局同步脚本，也不要再把 `auto_research` 下的旧工作区当成主入口。

```When Editing
本文档作用: 工程工作流程 (调试 / 发布); MUST NOT 写工程说明 (→ README.md) / LLM 约束 (→ AGENTS.md)
遵循 AGENTS.md 文档编写规范
- 所有段落均为条件段, 根据工程实际决定保留或删除; 存在即为明确流程, MUST NOT 附加强度标记
- 发布内按顺序编号步骤; 顶部 TL;DR ≤ 5 行; 删除子段后重编号保持连续
- 风险点 / 不可逆操作用 `>` 引用块; 高危操作 MUST 标禁用条件
```

# 调试

```bash
./scripts/debug.sh DEVELOPMENT_TEAM    # Debug 构建 + 后台重启本 worktree 实例, 输出 pid=<PID>
./scripts/debug.sh quit                # 退出本 worktree 实例 (删 worktree 前执行)
```

- Debug 实例启停 + 取 pid 只经 `debug.sh`; NEVER `pkill` / `killall` / `pgrep -f` 按名 (误杀其他 worktree 实例), NEVER 绕过 `debug.sh` 自行复制 / 改 bundle id 启动

# 发布

行为 / 交付物变更完成后执行; 纯文档调整不触发。交付 = 预部署 + commit + tag + push。

## TL;DR

1. 写 changelog: `CHANGELOG.md` 顶部 `## [Unreleased]` 段, 随改动 commit 到 worktree 分支
2. 发布: `./scripts/release.sh [minor] DEVELOPMENT_TEAM`
3. 收尾: `./scripts/debug.sh quit`

## 1. 写 changelog

- `CHANGELOG.md` 顶部新增 `## [Unreleased]` 段 (版本号 + 日期由 `release.sh` 填写)
- 版本号: 默认递增 PATCH; 首次发布 / 超大功能更新 -> `minor`; NEVER MAJOR (除非人类主动要求)
- 上版 bug -> 修复后发新 PATCH; NEVER amend 已发布 commit / 移动或删除已推送 tag / force push

## 2. 发布

信赖并执行 `./scripts/release.sh [minor] DEVELOPMENT_TEAM` (封装: 锁定发布 -> rebase 到主分支 -> swiftformat / swiftlint 验证 -> 按主分支版本号重算 + tag 查重 -> 写 `version.xcconfig` + changelog -> `install-local.sh` 预部署 (Release 构建 + 装 `/Applications` + 后台启动) -> commit -> merge --ff-only -> annotated tag -> push)

> NEVER 在 Bash 工具内联执行发布命令链 (zsh 下 `set -e` 无效, 管道吞失败, 多会话并行发布撞同号 tag)。脚本失败 -> 修复原因后重跑 (commit 前失败已自动还原版本文件)。

## 3. 收尾

```bash
./scripts/debug.sh quit    # 在 worktree 内执行
```

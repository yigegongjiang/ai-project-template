```When Editing
本文档作用: 工程工作流程 (调试 / 发布); MUST NOT 写工程说明 (→ README.md) / LLM 约束 (→ AGENTS.md)
遵循 AGENTS.md 文档编写规范
- 所有段落均为条件段, 根据工程实际决定保留或删除; 存在即为明确流程, MUST NOT 附加强度标记
- 发布内按顺序编号步骤; 顶部 TL;DR ≤ 5 行; 删除子段后重编号保持连续
- 风险点 / 不可逆操作用 `>` 引用块; 高危操作 MUST 标禁用条件
```

# 调试

```bash
./scripts/install-device.sh DEVELOPMENT_TEAM [UDID]    # Release 构建 + 安装到 iPad + 启动; 省略 UDID = 自动选唯一已连接 iPad; 末行输出 udid=<UDID>
```

- 验证: `agent-device open com.yigegongjiang.jj-template --platform ios --udid <UDID>` -> `agent-device snapshot -i` / `agent-device screenshot <path>` 确认
- iPad 锁屏 / Developer Mode 关闭 -> 安装 / 启动失败
- 多 worktree 并行: 真机安装 + 验证串行执行

# 发布

行为 / 交付物变更完成后执行; 纯文档调整不触发。交付 = 预部署 + commit + tag + push。

## TL;DR

1. 写 changelog: `CHANGELOG.md` 顶部 `## [Unreleased]` 段, 随改动 commit 到 worktree 分支
2. 发布: `./scripts/release.sh [minor] DEVELOPMENT_TEAM [UDID]`

## 1. 写 changelog

- `CHANGELOG.md` 顶部新增 `## [Unreleased]` 段 (版本号 + 日期由 `release.sh` 填写)
- 版本号: 默认递增 PATCH; 首次发布 / 超大功能更新 -> `minor`; NEVER MAJOR (除非人类主动要求)
- 上版 bug -> 修复后发新 PATCH; NEVER amend 已发布 commit / 移动或删除已推送 tag / force push

## 2. 发布

信赖并执行 `./scripts/release.sh [minor] DEVELOPMENT_TEAM [UDID]` (封装: 锁定发布 -> rebase 到主分支 -> swiftformat / swiftlint 验证 -> 按主分支版本号重算 + tag 查重 -> 写 `version.xcconfig` + changelog -> `install-device.sh` 预部署 (Release 构建 + 装 iPad + 启动) -> commit -> merge --ff-only -> annotated tag -> push)

> NEVER 在 Bash 工具内联执行发布命令链 (zsh 下 `set -e` 无效, 管道吞失败, 多会话并行发布撞同号 tag)。脚本失败 -> 修复原因后重跑 (commit 前失败已自动还原版本文件)。

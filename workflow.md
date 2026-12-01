```When Editing
本文档作用: 模板工作流程 (验证 / 发布); MUST NOT 写模板说明 (→ README.md) / LLM 约束 (→ AGENTS.md)
遵循 base/AGENTS.md 文档编写规范
- 风险点 / 不可逆操作用 `>` 引用块
```

# 验证

改动 `base/` / `variants/` / `scripts/new-project.sh` 后, 对受影响的 variant 逐个执行:

```bash
./scripts/new-project.sh <variant> <name> <scratch-dir>                       # 生成到临时目录, NEVER 生成到 sub project 目录
git init --bare -b master <scratch-dir>/<name>.git                            # 本地空远端
git -C <scratch-dir>/<name> remote set-url origin <scratch-dir>/<name>.git    # release.sh 只推本地, 不碰 GitHub
```

- 在生成项目内按其 workflow.md 跑调试 + `release.sh minor` (覆盖空远端首发)
- `release.sh` 主流程改动: 另在任一 variant 测 worktree 分支发布 (主分支先前进一个 commit -> rebase + ff-merge + push)
- 脚本改动: `shellcheck`
- `release.sh` 同仓库串行。进程异常中止时，确认发布进程已退出，再清理 Git common directory 下的空 `release.lock` 目录。
- 清理测试产物: `/Applications/<name>.app` + `~/.config/<name>` / iPad `xcrun devicectl device uninstall app` / `~/.local/bin/<name>`

> `cloudflare-web` NEVER 真实 deploy (会在 Cloudflare 账号新建 Worker): 测试项目内把 `package.json#scripts.deploy` 改为 `react-router build` 并 commit 后再跑 `release.sh`。

# 发布

模板无版本号 / tag。验证通过 -> commit (Conventional Commits) -> push 当前分支; 已预授权。

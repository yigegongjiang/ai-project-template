```When Editing
本文档作用: 模板总览 (variant / 新建项目步骤); MUST NOT 写模板验证流程 (→ workflow.md) / LLM 约束 (→ AGENTS.md)
遵循 base/AGENTS.md 文档编写规范
- variant 增删 -> 同步表格
```

# ai-project-template

新 sub project 骨架模板: 一条命令生成 AI Only 工程 (AGENTS / README / workflow / CHANGELOG + 脚本 + 可运行代码骨架)。

## Variant

<!-- prettier-ignore -->
| variant | 工程类型 | 预部署 |
| --- | --- | --- |
| `macos-app` | Swift + AppKit macOS App | 装 `/Applications` + 后台启动 |
| `ipados-app` | Swift + UIKit iPad App | 装已连接 iPad + 启动 |
| `rust-cli` | Rust 单二进制 CLI | 装 `~/.local/bin` |
| `shell-cli` | Bash 单脚本 CLI | 装 `~/.local/bin` |
| `cloudflare-web` | Workers SSR + React Router | `wrangler deploy` 上线 |

- 生成结果 = `base/` (AGENTS.md + CLAUDE.md symlink + CHANGELOG.md) + `variants/<variant>/`
- 占位名 `jj-template` -> 项目名 (路径 + 文件内容); 版本从 `0.0.0` 起

## 新建项目

0. 无匹配 variant -> 先在本模板新增 variant 并按 [workflow.md](./workflow.md) 验证, 再生成
1. 生成: `./scripts/new-project.sh <variant> <name>` -> 模板上级目录下 `<name>/`; 已 git init + origin (同模板 host / owner) + 初始 commit
2. 远端: 以 origin 中 owner 的 gh 账号建私有仓库: `GH_TOKEN="$(gh auth token --user <owner>)" gh repo create <owner>/<name> --private`
3. system prompt: `~/.config/jj-agentic-launcher/project-prompts.yaml` 按项目性质把新路径加入对应分组; Xcode 类 variant 的分组 MUST 含 `sign`
4. 填写: 新项目 README 的占位段 (价值主张 / 核心要求 / 使用) + CHANGELOG `[Unreleased]` 首条
5. 首次发布: 先在新项目目录新开 session (AGENTS.md + yaml 注入只在 session 启动时加载; Xcode 类 variant 的 Team ID 来自 `sign`), 再执行 `release.sh minor` (-> `v0.1.0`)

已有仓库接入 variant (`new-project.sh` 拒绝已存在目录):

1. 生成到临时目录: `./scripts/new-project.sh <variant> <name> <scratch-dir>` -> 丢弃其 `.git`
2. 文件拷入已有仓库的 worktree 分支; 合并已有 AGENTS / README
3. 首次发布前先 ff-merge 进主分支, 再在主 checkout 执行 `release.sh minor`: `release.sh` 从主分支 commit 读版本文件, 主分支缺该文件 -> `fatal: path '<版本文件>' exists on disk, but not in '<commit>'`

> `macos-app` 图标为模板占位: 新项目替换 `Assets.xcassets` 内 `AppIcon` / `AppIconDebug`。

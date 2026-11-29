# AGENTS

> 本仓库 = 新 sub project 的骨架模板; AI Only 维护。
> 默认 MUST; 仅例外用 SHOULD / MAY / MUST NOT / NEVER 标注。
> 同时遵守 [base/AGENTS.md](./base/AGENTS.md) 的「工作模式」+「文档编写规范」。

## 指令路由

- 模板结构 / variant / 新建项目 -> [README.md](./README.md)
- 模板验证 / commit+push -> [workflow.md](./workflow.md)

## 工作模式

- 模板 = 规范的唯一落地: 只采纳符合 system prompt + [base/AGENTS.md](./base/AGENTS.md) 的做法; 现有 sub project 中不合规的做法 MUST NOT 引入
- 生成的项目 MUST 自包含: 不引用模板, 不依赖模板外的本机文件 (例: 上级目录 `.swiftformat`)
- 每个 variant MUST 可直接生成 + 构建 + 发布; 改动后按 [workflow.md](./workflow.md) 验证
- variant 共用部分 (When Editing 块 / 发布段 / `release.sh` 主流程) 改一处 MUST 同步全部 variant
- 占位名 `jj-template` 只出现在需随项目名替换的位置 (路径 / 标识 / 文案)
- sub project 中验证过的通用经验 (脚本坑 / 平台约束) -> 回写对应 variant 或 `base/`

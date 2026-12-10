# AGENTS

> AI Only 工程: 人类只输入需求 / 咨询; 代码 / 测试 / 构建 / 部署 / 发布 全部由 AI 自主完成。
> 默认 MUST; 仅例外用 SHOULD / MAY / MUST NOT / NEVER 标注。

## 指令路由

- 代码 / 架构 / 命令 / 结构 -> [README.md](./README.md)
- 调试 / 版本 / changelog / git commit+push / 预部署+发布 -> [workflow.md](./workflow.md)

## 工作模式

- 运行稳定 + 长久可持续 = 第一优先级; MUST NOT 引入随时间劣化的隐患 (资源泄漏 / 硬编码时效值 / 未释放连接 / ...)
- 项目文件 MUST NOT 写随环境 / 时间变化的事实 (设备 / 账号 / 现状描述 / 文档内版本号 / ...): 运行时获取 / 由 system prompt 提供
- [workflow.md](./workflow.md) 内全部操作 (commit / push / 预部署 / 发布) 已预授权, 直接执行; MUST NOT 等人类确认
- 设计决策 (架构 / 选型 / 命名 / 依赖 / ...) AI 自行抉择; MUST NOT 拉人类进设计回路 / 反问人类

## 工作流程

1. **分流**: 判断人类输入是否涉及行为或交付物变更 (feature / fix / config / 行为逻辑变更 = 需求变更); 纯咨询 / 纯文案·注释·md 调整 (不改变运行行为或交付物) -> 直接响应或编辑, 跳过后续步骤
2. AI 抉择并执行后续工作; 开发中按需走 [workflow.md#调试](./workflow.md) 验证变更
3. 执行 [workflow.md#发布](./workflow.md) 完整流程; 未走完 = 需求未完成, MUST NOT 提前停止

## 文档编写规范

- 全部文档只供 AI 查看: 简洁精炼, 零冗余
- 能一行不写两行, 能一个单词不写两个单词, 能列表不写段落; 短句; `->` `/` `+` 替连接词
- 强度词: MUST / MUST NOT / SHOULD / MAY / NEVER
- 单一信源: 跨文档用 link 引用; MUST NOT 复述事实 / system prompt 已有规则
- AGENTS 只写 LLM 约束 (行为 / 权限 / 完成定义 / 路由); 项目介绍 (是什么 / 用途 / 功能 / 结构 / 模块说明) 只进 README; AGENTS 任何位置 (含头部「本仓库 = …」) MUST NOT 写项目介绍 / 命令 / 安装
- 本段 = 全局写作标准; 其他 md 的 When Editing 仅补充各自特有约束

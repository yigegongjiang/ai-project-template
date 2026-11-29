```When Editing
本文档作用: 工程要点 (价值主张 / 使用 / 核心要求 / 架构约束); MUST NOT 写发布流程 (→ workflow.md) / LLM 约束 (→ AGENTS.md)
遵循 AGENTS.md 文档编写规范
- 只写重点; MUST NOT 写文件结构 / 功能流水账 / 代码可直接看出的细节
- 首行一行价值主张, MUST NOT 带 LLM 提示
- NEVER 写「开发」段 (VibeCoding 不向人类解释 dev 命令)
```

# jj-template

_一行价值主张: 是什么 + 解决什么问题_

## 使用

- _命令 + 参数概要; 无则删本段_

## 核心要求

- _项目专属硬约束 (数据边界 / 交互习惯 / 性能 ...); 无则删本段_

## 架构

- Rust 单二进制, 仅 macOS; 产物 `~/.local/bin/jj-template`
- 依赖从简: 标准库能做的 MUST NOT 引第三方 crate

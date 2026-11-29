```When Editing
本文档作用: 工程要点 (价值主张 / 核心要求 / 架构约束); MUST NOT 写发布流程 (→ workflow.md) / LLM 约束 (→ AGENTS.md)
遵循 AGENTS.md 文档编写规范
- 只写重点; MUST NOT 写文件结构 / 功能流水账 / 代码可直接看出的细节
- 首行一行价值主张, MUST NOT 带 LLM 提示
- NEVER 写「开发」段 (VibeCoding 不向人类解释 dev 命令)
```

# jj-template

_一行价值主张: 是什么 + 解决什么问题_

## 核心要求

- _项目专属硬约束 (数据边界 / 交互习惯 / 性能 ...); 无则删本段_

## 架构

- Swift + UIKit, 仅 iPad; NEVER 使用 SwiftUI; 无第三方依赖
- 纯代码 UI; NEVER storyboard / xib; Info.plist 由构建生成
- 原生 `jj-template.xcodeproj` + shared scheme `jj-template`; Automatic 签名, Team 只经脚本参数传入, NEVER 写入仓库文件
- 仅 Release 一个构建配置 (无 Debug); Bundle ID `com.yigegongjiang.jj-template`
- 持久化: iPadOS 无 `~/.config` -> App 沙盒 `Application Support/` 内 JSON 文件; 同样 MUST NOT UserDefaults

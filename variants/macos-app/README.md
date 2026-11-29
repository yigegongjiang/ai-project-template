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

- Swift + AppKit, 仅 macOS; NEVER SwiftUI; 无第三方依赖
- 纯代码 UI: `main.swift` 手动启动 `NSApplication`; NEVER storyboard / xib; 主菜单代码构建; Info.plist 由构建生成
- 原生 `jj-template.xcodeproj` + shared scheme `jj-template`; Automatic 签名, Team 只经脚本参数传入, NEVER 写入仓库文件
- Debug / Release 独立 PRODUCT_NAME + Bundle ID (Debug 加 `.debug`) + 图标 (`AppIconDebug`): 两者可同时运行, 系统授权互不影响
- 持久化只经 `ConfigStore.swift`; Debug 构建用 `.app` 同级 `debug-config/` (每个 worktree 独立, 随 build 删除); 缺失键 / null 取默认; 解析失败停写该文件 + 窗口副标题提示
  - `config.jsonc`: 用户选项 + 逐键说明; 界面操作时整文件重写; 手工编辑 (JSON5) 重启生效
  - `config.default.jsonc`: 全部默认值, 启动刷新, 仅供查阅
  - `state.json`: 界面状态 (含窗口位置)
- MUST NOT `setFrameAutosaveName` (隐式写 UserDefaults; Debug 实例共用 defaults 域, 多 worktree 互相覆盖)
- AX 后台操作: `NSPopUpButton` -> 覆写 cell `isAccessibilitySelectorAllowed` + `setAccessibilityValue` (set value 切换, 无需弹菜单); 仅悬停显示的控件常驻 AX 树; 自绘视图 -> 虚拟 `NSAccessibilityElement` 子节点

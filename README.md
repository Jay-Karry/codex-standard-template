# 🚀 Codex 标准规范模板

> 让 OpenAI Codex 项目开发标准化、一键化 —— 告别散乱的工作目录和重复的手动配置。
> 本方案适用于 Windows 平台，兼容 Cmd 和 PowerShell。

[![Gitee](https://img.shields.io/badge/Gitee-项目地址-c21d0e?logo=gitee)](https://gitee.com/xiao-xianzhou/codex-standard-template)
[![GitHub](https://img.shields.io/badge/GitHub-项目地址-181717?logo=github)](https://github.com/Jay-Karry/codex-standard-template)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Codex](https://img.shields.io/badge/Codex-0.142+-blue)](https://github.com/openai/codex)

---

## 📖 目录

- [为什么需要这套模板](#-为什么需要这套模板)
- [Codex 核心概念](#-codex-核心概念)
- [功能特性](#-功能特性)
- [快速开始](#-快速开始)
- [项目命名规范](#-项目命名规范)
- [项目结构说明](#-项目结构说明)
- [详细使用指南](#-详细使用指南)
- [Codex 的 .md 文件架构](#-codex-的-md-文件架构)
- [常见问题 FAQ](#-常见问题-faq)
- [包目录结构](#-包目录结构)
- [注意事项](#-注意事项)
- [贡献与许可](#-贡献与许可)

---

## 🎯 为什么需要这套模板

使用 Codex 开发时，你可能会遇到这些问题：

**❌ 项目散乱**：项目建在桌面、下载文件夹、临时目录各处，难以管理
**❌ 命名随意**：`test`、`demo`、`new-project`、`untitled` 满天飞
**❌ 配置缺失**：每次启动 Codex 都要手动配置，项目没有 AGENTS.md / CLAUDE.md
**❌ 重复劳动**：每个新项目都要手工创建目录结构和配置文件

**✅ 这套方案帮你解决**：

- 所有项目统一在 `Workspace/` 目录下
- 强制类型前缀 + 小写短横线命名，一眼看懂项目性质
- 每个项目自动生成完整的规范文件
- 一键创建、一键删除，附带会话清理

---

## 🧠 Codex 核心概念

### `create_goal` 是什么？

`create_goal` 是 Codex 的内置工具，用于**创建一个长期目标**（Goal），让 Codex 在多个会话回合中持续追踪进度。

```
用法：create_goal(objective="目标描述", token_budget=数字)
```

- **objective**：目标描述，告诉 Codex 要完成什么
- **token_budget**：可选，指定该目标可用的 token 预算（超出预算会自动停止）
- 目标状态：`active`（进行中）→ `complete`（完成）/ `blocked`（阻塞）
- 目标完成后，Codex 会报告最终的 token 使用量

**典型场景**：
- 大任务拆解：一个复杂功能拆成多个子目标，逐一追踪
- 预算控制：为特定任务分配 token 预算，防止超支
- 状态管理：明确告诉 Codex 任务已完成或遇到阻塞

### `commentary` 频道是什么？

`commentary` 是 Codex 在**工作过程中**发送实时更新的频道。当 Codex 在执行任务时（如搜索文件、修改代码、运行命令），它会通过此频道向你汇报当前进度和发现。

**特点**：
- 非正式、实时的中间状态更新
- 简短的一两句话说明正在做什么、为什么这么做
- 帮助你不必等待最终结果就能了解进展

### `final` 频道是什么？

`final` 是 Codex 在**完成所有工作后**发送最终总结的频道。这是你应该阅读的正式回复。

**特点**：
- 包含最终结果、做了什么、做出了什么决策
- 输出格式规范，包含变更摘要
- 是任务的"正式交付物"

### 三者关系

```
用户请求 → Codex 开始工作 → commentary 频道实时汇报进度
                           → 完成后 final 频道输出最终结果
                           → create_goal 跨任务追踪长周期目标
```

---

## ✨ 功能特性

| 功能 | 命令 | 说明 |
|---|---|---|
| 立即启动 Codex | `codex-new` 后自动启动 | 创建即用，无需手动 cd |
| 会话管理 | `python codex_sessions.py list` | 列出、筛选、删除 Codex 会话 |
| 一键删除项目 | `codex-remove web blog` | 删除项目目录 + 自动清理 Codex 会话记录 |
| 一键安装到新电脑 | `install-template.cmd` | 自动替换路径，复制规范文件到 Workspace |
| 全局命令支持 | `setup-global-codex-new.cmd` | 在任何目录都能用 `codex-new` / `codex-create` |
| 多 Workspace 切换 | 运行 setup 或 reinstall | 灵活切换项目集合 |
| 手动模板复用 | `templates/` 目录 | 直接复制到任意项目 |
| 立即启动 Codex | `codex-new` 后自动启动 | 创建即用，无需手动 cd |

---

## 🚀 快速开始

### 安装

```cmd
git clone https://gitee.com/xiao-xianzhou/codex-standard-template.git
cd codex-standard-template
install-template.cmd
```

按提示输入 Workspace 路径（直接回车使用默认路径 `%USERPROFILE%\Workspace`）。

### 创建项目

```cmd
cd %USERPROFILE%\Workspace
codex-new web blog
```

自动创建 `web-blog\` 目录并启动 Codex。

也可以用快捷命令创建实验项目：

```cmd
codex-create gateway-life
```

这会自动创建 `exp-gateway-life\`。下划线会规范化为短横线，例如 `gateway_life` 会变成 `gateway-life`。

### 删除项目

### 会话管理

`cmd
python codex_sessions.py list                    # 列出全部会话
python codex_sessions.py list --after 2026-07-09 # 按日期筛选
python codex_sessions.py delete <session_id>     # 删除单个会话
python codex_sessions.py delete-before 2026-07-09 # 按日期批量删除
python codex_sessions.py delete-all              # 清空全部（需确认）
`

**说明**：基于 state_5.sqlite 数据库，列出、筛选、删除 Codex 会话记录，与 codex resume --all 列表一致。

```cmd
codex-remove web blog
```

自动删除项目目录和 Codex 会话记录。

---

## 📛 项目命名规范

| 前缀 | 含义 | 示例 |
|---|---|---|
| `web-` | 网站、前端应用 | web-blog, web-admin-dashboard |
| `api-` | 后端服务、API | api-order-service, api-user-auth |
| `tool-` | 脚本、工具、CLI | tool-pdf-converter, tool-csv-merge |
| `ai-` | AI / ML 相关 | ai-image-classifier, ai-chat-bot |
| `exp-` | 实验性项目 | exp-gsap-animation, exp-webgpu-test |
| `docs-` | 文档、手册 | docs-team-handbook, docs-api-ref |

**规则**：
- 全**小写**字母
- 用**短横线 `-`** 连接单词
- 必须加**类型前缀**
- 禁止命名：`test`, `demo`, `new-project`, `untitled`, `temp`, `project1`

---

## 📁 项目结构说明

每个项目生成的结构如下：

```
Workspace/
└── web-blog/
    ├── AGENTS.md              # 项目约定（技术栈、规则、常用命令）
    ├── CLAUDE.md              # 项目上下文（目标、架构决策、工作流）
    ├── README.md              # 项目说明文档
    ├── .gitignore
    └── .codex/
        ├── config.toml        # Codex 项目级配置
        └── requirements.toml  # 依赖与约束说明
```

### 各文件用途

| 文件 | 用途 | 是否必须 |
|---|---|---|
| `AGENTS.md` | 告诉 Codex 项目的技术栈、代码规范、常用命令和特殊约定 | ✅ |
| `CLAUDE.md` | 项目上下文，包括目标、架构决策和工作流 | ✅ |
| `README.md` | 人类可读的项目说明 | ✅ |
| `.gitignore` | Git 忽略规则 | ✅ |
| `.codex/config.toml` | Codex 的运行时配置 | ✅ |
| `.codex/requirements.toml` | 项目依赖和约束说明 | ✅ |

---

## 📚 详细使用指南

### 创建项目

```cmd
codex-new web blog
```

支持的**类型**：`web`, `api`, `tool`, `ai`, `exp`, `docs`

**创建流程**：
1. 验证类型和名称是否合法
2. 检查项目是否已存在（避免覆盖）
3. 从模板复制文件，替换占位符
4. 自动启动 Codex 进入该项目

### 启动 Codex 的规范方式

```cmd
# 日常开发（推荐 YOLO 模式免确认）
codex --dangerously-bypass-approvals-and-sandbox -C path\to\project

# 或者使用我们的快捷命令（自动带 --dangerously 模式）
codex-new web blog
```

### 删除项目

```cmd
codex-remove web blog
codex-remove web-blog    # 也支持完整项目名
```

**删除流程**：
1. 删除项目目录（递归删除）
2. 搜索 Codex 全局状态文件，找到关联的会话记录
3. 执行 `codex delete <uuid>` 清理会话
4. 输出删除结果

### 安装全局命令

```cmd
setup-global-codex-new.cmd
```

**效果**：
- 在 `%USERPROFILE%\bin\` 创建 `codex-new.cmd`
- 在 `%USERPROFILE%\bin\` 创建 `codex-create.cmd`
- 在 `%USERPROFILE%\bin\` 创建 `codex-remove.cmd`
- 将该目录添加到系统 PATH 环境变量
- 重启终端后，**任何目录**下都能用 `codex-new` / `codex-create` / `codex-remove`

### 切换 Workspace

```cmd
# 进入新的 Workspace 目录
cd D:\MyProjects
# 重新运行安装脚本（从模板包复制）
D:\codex-standard-template\install-template.cmd
# 安装全局命令
setup-global-codex-new.cmd
```

---

## 📄 Codex 的 .md 文件架构

### 为什么需要 AGENTS.md 和 CLAUDE.md？

Codex 在启动时会读取工作目录下的配置文件，其中最重要的就是 `.md` 文件：

| 文件 | 读取时机 | 作用 |
|---|---|---|
| `AGENTS.md` | 每次启动时 | 当前项目的**硬性约定**，Codex 必须遵守 |
| `CLAUDE.md` | 每次启动时 | 项目**上下文**，帮助 Codex 理解项目背景 |

### 写入规范

**AGENTS.md 应包含**：
- 技术栈（语言、框架、包管理器、测试框架）
- 代码规范（缩进、命名风格、文件组织）
- 常用命令（安装、开发启动、测试、构建）
- 特殊约定（禁止做的事、必须做的事）

**CLAUDE.md 应包含**：
- 项目目标（一句话描述）
- 架构决策（关键技术选型和原因）
- 工作流（开发、测试、部署流程）

### 根目录 AGENTS.md

Workspace 根目录的 `AGENTS.md` **强制所有子项目遵守规范**：

```
Workspace/
├── AGENTS.md              ← 全局规范，所有子项目必须遵守
├── web-blog/
│   ├── AGENTS.md          ← 仅适用于 web-blog
│   └── ...
├── api-service/
│   ├── AGENTS.md          ← 仅适用于 api-service
│   └── ...
```

---

## ❓ 常见问题 FAQ

### Q: `codex-new xx` 创建到哪个目录？

A: 默认创建到 `%USERPROFILE%\Workspace\` 下。安装时你可以自定义路径，之后所有项目都在该路径下。

### Q: 如何完全删除项目并退出会话？

A: 使用 `codex-remove web blog`。它会：
1. 删除项目目录
2. 自动查找并删除关联的 Codex 会话（`codex delete <uuid>`）
3. 关闭 Codex 窗口即可退出当前会话

### Q: 为什么我的中文显示为乱码？

A: 由于 PowerShell 的编码问题，部分旧版本模板文件可能出现中文乱码。**解决方案**：
- 升级到最新版模板（v1.0+ 已修复）
- 或者手动删除项目，重新用 `codex-new` 创建

### Q: 怎么让 `codex-new` 全局可用？

A: 运行 `setup-global-codex-new.cmd`，然后重启终端。之后在任何目录都能用 `codex-new`、`codex-create` 和 `codex-remove`。

### Q: `codex-create gateway_life` 和 `codex-new exp gateway-life` 有什么区别？

A: `codex-create` 是快捷入口。只传项目名时默认使用 `exp` 类型，并把下划线规范化为短横线。

### Q: 不想用 `--dangerously-bypass-approvals-and-sandbox` 模式？

A: 编辑 `codex-new.cmd`，去掉 `--dangerously-bypass-approvals-and-sandbox` 参数即可。

### Q: 如何切换到另一个 Workspace 路径？

A: 重新安装模板到新路径即可：
```cmd
install-template.cmd
```
输入新的 Workspace 路径，所有脚本会自动更新。

### Q: 为什么 Codex 启动时提示 `no AGENTS.md found`？

A: 确保你在 Workspace 根目录下有 `AGENTS.md`。安装模板时会自动创建。如果缺失，手动复制 `AGENTS-root.md` 到 Workspace 根目录。

### Q: 模板文件中有占位符 `{project-name}` 和 `{project-type}`，它们会自动替换吗？

A: 是的，使用 `codex-new` 创建项目时，`new-project.ps1` 会自动将模板中的 `{project-name}` 替换为 `类型-名称`，`{project-type}` 替换为类型前缀。

### Q: `codex-remove` 命令找不到？

A: 确保：
1. 在 Workspace 目录下运行，或安装了全局命令
2. `codex-remove.cmd` 存在于 Workspace 目录中
3. 如果还没有，运行 `install-template.cmd` 重新安装

---

├── codex-remove.cmd             # 删除项目命令
├── codex_sessions.py            # 会话管理工具
```
codex-standard-template/
├── README.md                    # 本文档
├── install-template.cmd         # 一键安装入口（Cmd）
├── install-template.ps1         # 安装逻辑（PowerShell）
├── AGENTS-root.md               # 根 AGENTS.md 模板
├── codex-new.cmd                # 创建项目命令
├── codex-create.cmd             # 快捷创建实验项目命令
├── codex-remove.cmd             # 删除项目命令
├── codex-remove.ps1             # 删除逻辑
├── setup-global-codex-new.cmd   # 全局命令安装
├── new-project.ps1              # 项目创建脚本
├── .gitignore
└── templates/
    ├── AGENTS.md                # 项目 AGENTS.md 模板
    ├── CLAUDE.md                # 项目 CLAUDE.md 模板
    ├── README.md                # 项目 README.md 模板
    ├── .gitignore               # 项目 .gitignore 模板
    ├── config.toml              # .codex/config.toml 模板
    └── requirements.toml        # .codex/requirements.toml 模板
```

---

## ⚠️ 注意事项

- **所有项目必须位于同一个 Workspace 目录下**，禁止散乱放置
- 根目录的 `AGENTS.md` 强制所有子项目遵守命名和文件规范
- 启动 Codex 时建议使用 `-C <项目路径>`，避免工作目录混乱
- 安装脚本会自动替换路径，多台电脑使用只需复制模板包重新安装
- `codex-new.cmd` 默认使用 `--dangerously-bypass-approvals-and-sandbox` 模式，如需普通模式请手动编辑
- 删除项目前请确认已提交代码到 Git 仓库，`codex-remove` 不会先提交
- `codex-remove.ps1` 会搜索 Codex 状态文件删除会话，如果状态文件损坏可能无法清理

---

## 🤝 贡献与许可

欢迎提交 Issue 和 PR！如果你有更好的项目规范建议，或者想支持更多类型的项目，请直接贡献代码。

**许可证**：MIT

---

*让 Codex 开发更规范、更高效*
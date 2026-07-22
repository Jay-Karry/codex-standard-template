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
- [会话管理](#-会话管理)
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

`create_goal` 是 Codex 的内置工具，用于创建一个长期目标（Goal），让 Codex 在多个会话回合中持续追踪进度。

```
用法：create_goal(objective="目标描述", token_budget=数字)
```

- **objective**：目标描述，告诉 Codex 要完成什么
- **token_budget**：可选，指定该目标可用的 token 预算（超出预算自动停止）
- 目标状态：`active` → `complete` / `blocked`
- 目标完成后，Codex 会报告最终的 token 使用量

### `commentary` 频道是什么？

`commentary` 是 Codex 在工作过程中发送实时更新的频道。Codex 执行任务时（搜索文件、修改代码、运行命令），通过此频道向你汇报当前进度和发现。

### `final` 频道是什么？

`final` 是 Codex 在完成所有工作后发送最终总结的频道。包含最终结果、变更摘要、决策说明。

---

## ✨ 功能特性

| 功能 | 命令 | 说明 |
|---|---|---|
| 一键创建项目 | `codex-new web blog` | 创建项目目录 + 规范文件 + 自动启动 Codex |
| 快捷创建实验 | `codex-create gateway-life` | 默认 exp 类型，无需指定前缀 |
| 一键删除项目 | `codex-remove web blog` | 删除项目目录 + 自动清理 Codex 会话 |
| 会话列表 | `codex-session list` | 列出所有会话，含工作目录、沙箱模式、审批级别 |
| 项目列表 | `codex-project list` | 列出 Workspace 下所有标准化项目及完整路径 |
| 删除会话 | `codex-session delete <id>` | 删除指定会话 |
| 批量清理 | `codex-session delete-before <date>` | 删除指定日期前的会话 |
| 清空全部 | `codex-session delete-all` | 删除全部会话（需确认） |
| 安装到新电脑 | `install-template.cmd` | 自动替换路径，复制文件到 Workspace |
| 全局命令 | `setup-global-codex-new.cmd` | 在任何目录都能用 codex-new / codex-create / codex-remove / codex-session |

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

快捷创建实验项目：

```cmd
codex-create gateway-life
```

这会自动创建 `exp-gateway-life\`。

### 删除项目

```cmd
codex-remove web blog
```

自动删除项目目录和 Codex 会话记录。

### 管理会话

```cmd
codex-session list
```

输出示例：

```
  #        Date      Time   Sandbox  Approval Source  CWD                                        Title
-------------------------------------------------------------------------------
  1  2026-07-17  14:30:00  danger   no-app   cli    C:\Users\Administrator\Workspace\web-blog\  Blog project
  2  2026-07-16  10:15:00  default  on-req   cli    C:\Users\Administrator\Workspace\api-user\  API service
```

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
- 全小写字母
- 用短横线 `-` 连接单词
- 必须加类型前缀
- 禁止命名：`test`, `demo`, `new-project`, `untitled`, `temp`, `project1`

---

## 📁 项目结构说明

每个项目生成的结构如下：

```
Workspace/
└── web-blog/
    ├── AGENTS.md              # 项目约定
    ├── CLAUDE.md              # 项目上下文
    ├── README.md              # 项目说明
    ├── .gitignore
    └── .codex/
        ├── config.toml        # Codex 项目级配置
        └── requirements.toml  # 依赖与约束
```

---

## 📚 详细使用指南

### 创建项目

```cmd
codex-new web blog
```

支持类型：`web`, `api`, `tool`, `ai`, `exp`, `docs`

创建流程：
1. 验证类型和名称是否合法
2. 检查项目是否已存在（避免覆盖）
3. 从模板复制文件，替换占位符
4. 自动启动 Codex 进入该项目

### 启动 Codex 的规范方式

```cmd
# 快捷方式（自动带免审批模式）
codex-new web blog

# 手动指定
codex --dangerously-bypass-approvals-and-sandbox -C path\to\project
```

### 删除项目

```cmd
codex-remove web blog
codex-remove web-blog    # 也支持完整项目名
```

删除流程：
1. 删除项目目录
2. 搜索 Codex 会话记录并清理
3. 执行 `codex delete <uuid>`

### 安装全局命令

```cmd
setup-global-codex-new.cmd
```

安装后支持的命令：

| 命令 | 功能 |
|---|---|
| `codex-new web blog` | 创建项目 + 启动 Codex |
| `codex-create blog` | 快速创建实验项目 |
| `codex-remove web blog` | 删除项目 + 清理会话 |
| `codex-session list` | 列出所有会话 |
| `codex-project list` | 列出所有标准化项目 |
| `codex-session delete <id>` | 删除指定会话 |
| `codex-session delete-before <date>` | 批量清理 |
| `codex-session delete-all` | 清空所有会话 |

### 切换 Workspace

```cmd
cd D:\MyProjects
D:\codex-standard-template\install-template.cmd
setup-global-codex-new.cmd
```

---

## 🛠 会话管理

`codex-session` 命令基于 SQLite 数据库，列出、筛选、删除 Codex 会话记录，与 `codex resume --all` 列表一致。

### 命令列表

```cmd
codex-session list                          # 列出全部会话
codex-session list --after 2026-07-09       # 筛选指定日期后的会话
codex-session delete 019f40d0-xxxx          # 删除单个会话
codex-session delete-before 2026-07-09      # 按日期批量删除
codex-session delete-all                     # 清空全部（需确认）
```

### 列表输出说明

| 列 | 说明 |
|---|---|
| `#` | 序号 |
| `Date` | 最后更新日期 |
| `Time` | 最后更新时间 |
| `Sandbox` | 沙箱模式 |
| `Approval` | 审批级别 |
| `Source` | 会话来源（cli/web） |
| `CWD` | 工作目录 |
| `Title` | 会话标题 |

---

## 📄 Codex 的 .md 文件架构

### 为什么需要 AGENTS.md 和 CLAUDE.md？

| 文件 | 读取时机 | 作用 |
|---|---|---|
| `AGENTS.md` | 每次启动时 | 当前项目的硬性约定 |
| `CLAUDE.md` | 每次启动时 | 项目上下文 |

### 写入规范

**AGENTS.md 应包含**：技术栈、代码规范、常用命令、特殊约定
**CLAUDE.md 应包含**：项目目标、架构决策、工作流

### 根目录 AGENTS.md

Workspace 根目录的 `AGENTS.md` 强制所有子项目遵守规范。

---

## ❓ 常见问题 FAQ

### Q: `codex-new xx` 创建到哪个目录？

A: 默认创建到 `%USERPROFILE%\Workspace\` 下。

### Q: 如何完全删除项目并退出会话？

A: 使用 `codex-remove web blog`。它会删除目录 + 清理会话。

### Q: 怎么让全局命令可用？

A: 运行 `setup-global-codex-new.cmd`，重启终端。

### Q: `codex-session` 命令找不到？

A: 确保运行了 `setup-global-codex-new.cmd` 并重启了终端。

---

## 📦 包目录结构

```
codex-standard-template/
├── README.md                    # 本文档
├── install-template.cmd         # 一键安装入口（Cmd）
├── install-template.ps1         # 安装逻辑（PowerShell）
├── AGENTS-root.md               # 根 AGENTS.md 模板
├── codex-new.cmd                # 创建项目命令
├── codex-create.cmd             # 快捷创建命令
├── codex-remove.cmd             # 删除项目命令
├── codex-remove.ps1             # 删除逻辑
├── codex-session.cmd            # 会话管理命令
├── codex_sessions.py            # 会话管理逻辑
├── setup-global-codex-new.cmd   # 全局命令安装
├── new-project.ps1              # 项目创建脚本
├── .gitignore
└── templates/
    ├── AGENTS.md
    ├── CLAUDE.md
    ├── README.md
    ├── .gitignore
    ├── config.toml
    └── requirements.toml
```

---

## ⚠️ 注意事项

- 所有项目必须位于同一个 Workspace 目录下
- 根目录的 `AGENTS.md` 强制所有子项目遵守规范
- `codex-new.cmd` 默认使用 `--dangerously-bypass-approvals-and-sandbox` 模式
- 删除项目前请确认已提交代码到 Git 仓库
- `codex-session` 依赖 Python 3，确保系统已安装 Python

---

## 🤝 贡献与许可

欢迎提交 Issue 和 PR。许可证：MIT

---

*让 Codex 开发更规范、更高效*

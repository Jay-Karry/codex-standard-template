# 🚀 Codex 标准规范模板

> 让 Codex 项目开发标准化、一键化 —— 从此告别散乱的工作目录和重复的手动配置。

[![Gitee](https://img.shields.io/badge/Gitee-项目地址-c21d0e?logo=gitee)](https://gitee.com/xiao-xianzhou/codex-standard-template)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Codex](https://img.shields.io/badge/Codex-0.142+-blue)](https://github.com/openai/codex)

---

## 概述

**Codex 标准规范模板** 是一套针对 OpenAI Codex 开发者的项目标准化方案。

它解决了三个核心痛点：

- **项目散乱**：所有项目统一放在一个 Workspace 目录下，不再散落桌面和下载文件夹
- **命名随意**：强制类型前缀 + 小写短横线命名，一眼看懂项目性质
- **配置缺失**：每个项目自动生成 `AGENTS.md`、`CLAUDE.md`、`.codex/config.toml` 等必备文件

---

## 功能特性

| 功能 | 命令 | 说明 |
|---|---|---|
| 一键创建项目 | `codex-new web blog` | 创建项目目录 + 规范文件 + 自动启动 Codex |
| 一键删除项目 | `codex-remove web blog` | 删除项目目录 + 自动清理会话记录 |
| 一键安装到新电脑 | `install-template.cmd` | 自动替换路径，复制规范文件 |
| 全局命令支持 | `setup-global-codex-new.cmd` | 在任何目录都能用 `codex-new` |
| 多 Workspace 切换 | 运行 setup 或 reinstall | 灵活切换项目集合 |
| 手动模板复用 | `templates/` 目录 | 直接复制到任意项目 |

---

## 快速开始

### 安装

```cmd
git clone https://gitee.com/xiao-xianzhou/codex-standard-template.git
cd codex-standard-template
install-template.cmd
```

按提示输入 Workspace 路径（直接回车使用默认路径）。

### 创建项目

```cmd
codex-new web blog
```

自动创建 `C:\Users\你的用户名\Workspace\web-blog\` 并启动 Codex。

### 删除项目

```cmd
codex-remove web blog
```

自动删除项目目录和会话记录。

---

## 项目命名规范

| 前缀 | 含义 | 示例 |
|---|---|---|
| `web-` | 网站、前端应用 | web-blog |
| `api-` | 后端服务、API | api-order-service |
| `tool-` | 脚本、工具、CLI | tool-pdf-converter |
| `ai-` | AI / ML 相关 | ai-image-classifier |
| `exp-` | 实验性项目 | exp-gsap-animation |
| `docs-` | 文档、手册 | docs-team-handbook |

---

## 生成的每个项目结构

```
workspace/
└── web-blog/
    ├── AGENTS.md              # 项目约定（技术栈、规则、命令）
    ├── CLAUDE.md              # 项目上下文（目标、架构决策）
    ├── README.md              # 项目说明
    ├── .gitignore
    └── .codex/
        ├── config.toml        # Codex 项目级配置
        └── requirements.toml  # 依赖与约束
```

---

## 详细使用说明

### 安装后的用法

```cmd
codex-new web blog
```

支持类型：`web`, `api`, `tool`, `ai`, `exp`, `docs`

### 删除项目

```cmd
codex-remove web blog
```

或传完整项目名：

```cmd
codex-remove web-blog
```

### 全局命令与 Workspace 切换

安装全局命令：

```cmd
setup-global-codex-new.cmd
```

重启终端后，在任何地方都能用 `codex-new`。

切换 Workspace：进入目标 Workspace 目录，运行 `setup-global-codex-new.cmd` 即可。

---

## 包目录结构

```
codex-standard-template/
├── README.md                    # 本文档
├── install-template.cmd         # 一键安装入口
├── install-template.ps1         # 安装逻辑
├── AGENTS-root.md               # 根 AGENTS.md 模板
├── codex-new.cmd               # 创建项目命令
├── codex-remove.cmd             # 删除项目命令
├── codex-remove.ps1             # 删除逻辑
├── setup-global-codex-new.cmd  # 全局命令安装
├── new-project.ps1             # 项目创建脚本
└── templates/
    ├── AGENTS.md
    ├── CLAUDE.md
    ├── README.md
    ├── .gitignore
    ├── config.toml
    └── requirements.toml
```

---

## 注意事项

- 所有项目必须位于同一个 Workspace 目录下，禁止散乱放置
- 根目录的 `AGENTS.md` 强制所有子项目遵守命名和文件规范
- 启动 Codex 时使用 `codex -C <项目路径>`，避免工作目录混乱
- 安装脚本会自动替换路径，多个电脑使用只需复制模板包重新安装
- 硬编码的默认路径 `C:\Users\Administrator\Workspace` 会在安装时自动替换

---

## 贡献

欢迎提交 Issue 和 PR！如果你有更好的项目规范建议，或者想支持更多类型的项目，请直接贡献代码。

---

## 许可证

MIT

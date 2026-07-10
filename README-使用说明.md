# Codex 标准规范模板包

本模板包用于快速复用 Codex 项目规范。支持一键安装到任意 Workspace，自动替换路径。

---

## 一键安装（推荐）

把整个 `Codex标准规范模板` 文件夹复制到目标电脑，进入目录：

```cmd
cd 目标电脑上\Codex标准规范模板
```

运行安装脚本：

```cmd
install-template.cmd
```

按提示输入 Workspace 路径（直接回车则使用默认路径 `C:\Users\你的用户名\Workspace`）。

安装完成后即可使用：

```cmd
codex-new web blog
```

如需同时安装全局命令（在任何目录都能用）：

```cmd
install-template.cmd -InstallGlobal
```

---

## 安装后的用法

安装完成后，在 Workspace 目录下使用：

```cmd
codex-new web blog
```

这会：
1. 自动创建 `web-blog/` 目录
2. 生成 `AGENTS.md`、`CLAUDE.md`、`.codex/config.toml` 等全套规范文件
3. 自动启动 `codex --dangerously-bypass-approvals-and-sandbox -C`

如果项目已存在，会直接启动 Codex 进入该项目。

支持类型：`web`, `api`, `tool`, `ai`, `exp`, `docs`

---

## 删除项目

新建的项目如果不想用了，使用 `codex-remove` 删除：

```cmd
codex-remove web blog
```

这会：
1. 删除项目目录
2. 自动查找并删除对应的会话记录

如果只传一个参数，按完整项目名处理：

```cmd
codex-remove web-blog
```

---

## 全局命令与 Workspace 切换

### 全局命令指向哪个 Workspace

安装全局命令后，`codex-new` 指向的是**安装时指定的 Workspace 路径**。例如：

- 安装时输入 `C:\Users\Administrator\Workspace`，则全局 `codex-new` 创建项目到 `C:\Users\Administrator\Workspace\`
- 安装时输入 `C:\Users\Administrator\CodexWorkspace`，则创建到 `C:\Users\Administrator\CodexWorkspace\`

### 切换全局命令到另一个 Workspace

方法一：进入目标 Workspace，运行 setup 脚本

```cmd
cd C:\Users\Administrator\CodexWorkspace
setup-global-codex-new.cmd
```

重启终端后，全局 `codex-new` 就会指向 CodexWorkspace。

方法二：重新运行 install-template

```cmd
cd Codex标准规范模板
install-template.cmd -InstallGlobal
```

输入新的 Workspace 路径即可。

### 本地命令 vs 全局命令

| 命令 | 路径 | 指向哪个 Workspace |
|---|---|---|
| `codex-new`（全局） | `C:\Users\你的用户名\bin\codex-new.cmd` | 安装时指定的 Workspace |
| `.\codex-new`（本地） | `Workspace\codex-new.cmd` | 所在目录 |

如果你有多个 Workspace，可以在每个 Workspace 里放一份 `codex-new.cmd` 和 `new-project.ps1`，进入该目录后用 `.\codex-new` 创建项目。

---

## 手动复制模板

如果不想用脚本，也可以手动复制：

1. 复制 `templates\` 下的所有文件到新项目根目录
2. 把 `config.toml` 和 `requirements.toml` 移动到 `.codex\` 目录
3. 根据项目实际情况填写内容

---

## 类型前缀说明

| 前缀 | 含义 | 示例 |
|---|---|---|
| `web-` | 网站、前端应用 | web-blog |
| `api-` | 后端服务、API | api-order-service |
| `tool-` | 脚本、工具、CLI | tool-pdf-converter |
| `ai-` | AI / ML 相关 | ai-image-classifier |
| `exp-` | 实验性项目 | exp-gsap-animation |
| `docs-` | 文档、手册 | docs-team-handbook |

---

## 注意事项

- 总工作目录建议固定为 `C:\Users\你的用户名\Workspace` 或类似路径
- 根目录下应放一份全局 `AGENTS.md`（安装时会自动生成），强制所有子项目遵守命名和文件规范
- 启动 Codex 时使用 `codex -C <项目路径>`，避免工作目录混乱
- 如果你已经有一个 Workspace 在运行，想再建一个，直接复制模板包到新位置，运行 install-template 即可



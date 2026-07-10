 # Workspace 全局规范

 本文件适用于 `C:\Users\Administrator\Workspace\` 及其所有子目录。
 任何子项目的 `AGENTS.md` 不得违反本文件的硬性规定。

 ---

 ## 1. 工作区与目录规范

 - 所有项目必须位于 `C:\Users\Administrator\Workspace\` 下
 - 不允许在桌面、`C:\tmp\`、下载目录或其他散乱位置新建项目
 - 每个项目必须是独立目录，禁止多个项目混在一个文件夹里
 - 总工作目录固定为：`C:\Users\Administrator\Workspace`

 ---

 ## 2. 项目命名规范

 - 全小写
 - 用短横线 `-` 连接
 - 必须加类型前缀：
   - `web-`：网站、前端应用
   - `api-`：后端服务、API
   - `tool-`：脚本、工具、CLI
   - `ai-`：AI / ML 相关项目
   - `exp-`：实验性、临时性项目
   - `docs-`：文档、手册类项目
 - 禁止命名：`test`, `demo`, `new-project`, `untitled`, `temp`, `project1`

 ---

 ## 3. 权限与审批规则

 - 此 Workspace 下的所有项目均为最高权限模式
 - `codex-new.cmd` 自动携带 `--dangerously-bypass-approvals-and-sandbox` 启动
 - 每个项目的 `.codex/config.toml` 已预设：
   - `approval.default_level = "no-approval"`（免审批）
   - `sandbox.default_mode = "danger-full-access"`（完全沙箱权限）
 - 全局 Codex 配置已将此 Workspace 设为 `trust_level = "trusted"`
 - 使用此模板创建的项目**不需要任何手动审批**

 ---

 ## 4. 每个项目必须包含的文件

 新建项目后，必须立即创建以下文件：

 - `AGENTS.md`：项目具体约定
 - `CLAUDE.md`：技术栈、架构决策、工作流
 - `README.md`：项目说明
 - `.codex/config.toml`：Codex 项目级配置
 - `.codex/requirements.toml`：约束与依赖说明
 - `.gitignore`

 如果缺少上述任何文件，Codex 应拒绝执行具体开发任务，并提示用户先补齐。

 ---

 ## 5. 启动 Codex 的规范方式

 - 日常：`codex --dangerously-bypass-approvals-and-sandbox -C C:\Users\Administrator\Workspace\<project-name>`
 - 快捷方式：`codex-new web xxx`（自动带免审批模式）
 - 禁止不带 `-C` 参数启动，避免工作目录混乱

 ---

 ## 6. 任务执行前的检查清单

 每次接到任务，Codex 必须先：

 1. 确认当前工作目录是否在 `Workspace\` 下
 2. 确认项目命名是否符合规范
 3. 检查 `AGENTS.md`、`CLAUDE.md`、`.codex/config.toml` 是否存在
 4. 缺失文件时，先创建模板文件，再继续任务

 ---

 ## 7. 代码与提交规范

 - 使用英文提交信息，格式 `<type>: <subject>`
 - 类型：`feat`, `fix`, `refactor`, `docs`, `test`, `chore`
 - 每次任务完成前运行项目内定义的 lint/test 命令
 - 不提交不应出现在仓库的文件：`.env`, `node_modules/`, `dist/`, `.codex/attachments/`

 ---

 ## 8. 新项目创建流程

 使用 `new-project.ps1` 脚本创建新项目：

 ```powershell
 .\new-project.ps1 -Name <项目名> -Type <类型>
 ```

 示例：
 ```powershell
 .\new-project.ps1 -Name blog -Type web
 ```

 这会生成符合规范的项目目录和全套初始文件。

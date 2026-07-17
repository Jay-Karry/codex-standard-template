 # Codex 完全手册

 整合基础玩法、配置层级、CLI 用法、会话管理与已安装插件指南。

 ---

 ## 1. Codex 是什么

 Codex 是 OpenAI 基于 GPT-5 的 coding agent。它和你的 IDE / CLI 共享同一个 workspace，你可以用自然语言描述任务，它会负责：

 - 读取并理解代码
 - 运行 shell 命令
 - 编辑、创建、删除文件
 - 调用工具（搜索、MCP、测试等）
 - 验证结果并给出总结

 当前会话默认是 **Default 模式**：你说任务，它直接执行。需要它先规划再动手的，可以切到 **Plan 模式**。

 ---

 ## 2. 两种工作模式

 | 模式 | 特点 | 适用场景 |
 |---|---|---|
 | **Default** | 收到任务后直接分析、执行、反馈 | 日常 coding、改 bug、跑命令 |
 | **Plan** | 先制定计划，经你确认或调整后再执行 | 复杂重构、多步骤任务、需要你先审方案 |

 Plan 模式适合"先别动，给我看看打算怎么做"的场景。

 ---

 ## 3. 指令与配置层级（越小越具体）

 Codex 会按"就近优先"原则读取这些文件：越具体的文件越优先。

 | 层级 | 文件 | 作用 |
 |---|---|---|
 | 单次任务 | prompt / thread context | 只影响当前这轮对话 |
 | 仓库/子目录 | `AGENTS.md` | 项目持久约定：代码风格、命令、验证步骤、review 规则。子目录里的 `AGENTS.md` 会覆盖上层的 |
 | 项目上下文 | `CLAUDE.md` | 项目级上下文：技术栈、架构决策、工作流 |
 | 项目配置 | `.codex/config.toml` | 信任级设置：沙箱、MCP、hooks、默认模型、reasoning 等 |
 | 项目约束 | `.codex/requirements.toml` | 依赖/环境/策略约束 |
 | 可复用工作流 | `SKILL.md` | 封装某个特定任务的流程和参考资源 |
 | 可安装扩展 | `.codex-plugin/plugin.json` | 插件：打包多个 skills + 命令、工具、MCP 配置、hooks、资源 |
 | 全局 | 全局 config / guidance | 跨仓库的个人默认设置 |

 **给项目定规矩，最实用的入口是放一个 `AGENTS.md` 在项目根目录。**

 ### 3.1 `AGENTS.md` 示例

 ```markdown
 # Project conventions

 ## Tech stack
 - Next.js 14 + TypeScript + Tailwind
 - Prisma + PostgreSQL

 ## Rules
 - Always use `pnpm`, never `npm`
 - Run `pnpm lint` and `pnpm test` before finishing
 - Prefer Server Components unless client interactivity is required
 ```

 ### 3.2 `SKILL.md` 示例

 ```markdown
 ---
 name: hyperframes
 description: READ THIS FIRST for any video/animation request...
 ---

 # HyperFrames - start here
 HyperFrames renders video from HTML...
 ```

 ### 3.3 `plugin.json` 与 SKILL.md 的关系

 插件是可安装的扩展包，典型结构：

 ```
 my-plugin/
 ├── .codex-plugin/
 │   └── plugin.json      # 插件元数据：名称、版本、skills、commands、tools、mcp、hooks
 ├── skills/
 │   └── some-task/
 │       └── SKILL.md     # 具体任务的工作流说明
 ├── README.md
 └── assets/
 ```

 `plugin.json` 决定插件有哪些能力，`SKILL.md` 决定某个能力内部怎么执行。

 ---

 ## 4. 沟通频道：commentary vs final

 Codex 在干活时会通过两个频道和你沟通：

 | 频道 | 作用 | 什么时候看到 |
 |---|---|---|
 | **commentary** | 实时进展：正在读哪些文件、准备改什么、跑命令的结果 | 工作过程中 |
 | **final** | 最终总结：实际改了什么、验证结果、下一步建议 | 全部完成后 |

 commentary 是"碎碎念/进度"，final 是"正式汇报"。

 ---

 ## 5. 目标管理：create_goal / update_goal

 复杂或长期任务可以用 `create_goal` 登记一个目标：

 - `create_goal`：创建目标，可指定 objective 和 token budget
 - `update_goal`：标记目标 `complete`（完成）或 `blocked`（阻塞）

 普通小任务不需要创建 goal；只有明显需要多轮跟踪的大任务才用。

 ---

 ## 6. CLI 正确姿势

 ### 6.1 基础启动

 ```bash
 # 进入项目目录后启动
 codex -C /path/to/your/project
 ```

 ### 6.2 常用命令

 ```bash
 # 查看所有会话
 codex resume --all

 # 继续最近一个会话
 codex resume --last

 # 继续指定会话
 codex resume <thread-id>
 ```

 ### 6.3 审批与沙箱

 ```bash
 # 跳过审批和沙箱限制（危险操作，慎用）
 codex -s danger-full-access
 codex --dangerously-bypass-approvals-and-sandbox
 ```

 ### 6.4 推荐工作流

 | 场景 | 命令 |
 |---|---|
 | 日常 coding | `codex -C 项目路径` |
 | 危险操作 | `codex -s danger-full-access -C 项目路径` |
 | 继续上次 | `codex resume --last` |
 | 查看历史 | `codex resume --all` |

 ---

 ## 7. 会话存储位置

 会话数据主要存在两处：

 ```
 C:\Users\Administrator\.codex\
 ├── .codex-global-state.json   # 会话索引 + 配置元数据
 └── attachments\                # 附件/截图

 C:\Users\Administrator\AppData\Local\Codex\
 └── sessions\
     └── {thread-id}\
         ├── state.json
         ├── messages.json
         └── ...
 ```

 ---

 ## 8. 实际玩法流程

 1. **给任务描述**：尽量带上下文（路径、目标、约束、参考文件）。
 2. **Codex 读上下文**：项目里的 `AGENTS.md`、`CLAUDE.md`、`.codex/config.toml`，以及命中任务触发的 `SKILL.md`。
 3. **制定/执行计划**：Default 模式直接动手，Plan 模式先给方案。
 4. **实时反馈**：在 commentary 频道更新进度。
 5. **完成总结**：在 final 频道给出结果。
 6. **复杂任务**：用 `create_goal` 跟踪，重复工作流写成 skill 或插件复用。

 ---

 ## 9. 管理建议

 - **清理旧会话**：不用的直接删 `codex delete <thread-id>`
 - **固定工作目录**：新会话指定 `-C`，避免每次混乱
 - **保留高价值会话**：`danger-full-access` 或最近 3-5 个有价值的会话可以留着，其余只读/旧的可以清理

 ---

 ## 10. 常见误区

 - `AGENTS.md` 不是"所有上层都生效"，而是**就近覆盖**：子目录里的会覆盖项目根目录的。
 - `create_goal` 不是必须的，普通任务不需要。
 - `-s danger-full-access` 会跳过安全和审批，只在你完全信任当前目录和任务时使用。

 ---

 ## 11. 已安装插件使用指南

 当前环境共安装 7 个插件，覆盖文档、表格、演示文稿、PDF、模板和视频制作。

 ### 11.1 Documents（Word / Google Docs）

 - **功能**：创建、编辑、检查和导出 DOCX 文件
 - **触发词**：`doc`, `docs`, `document`, `Word`, `Google Docs`, `docx`, `memo`, `report`, `write`
 - **示例**：
   - "将以下内容生成一份 Word 文档，标题为项目周报"
   - "编辑 C:\report.docx，在第3段后插入一个表格"

 ### 11.2 Spreadsheets（Excel / Google Sheets）

 - **功能**：创建、编辑、分析、可视化 XLSX/CSV/TSV
 - **触发词**：`sheet`, `sheets`, `spreadsheet`, `Excel`, `Google Sheets`, `CSV`, `xlsx`, `workbook`
 - **示例**：
   - "创建一个电子表格来分析公司财务状况"
   - "将这份 CSV 导入并分析交易"

 ### 11.3 Presentations（PowerPoint / Google Slides）

 - **功能**：创建、编辑、渲染 PPTX
 - **触发词**：`slides`, `slide`, `deck`, `presentation`, `PowerPoint`, `Google Slides`, `ppt`, `pptx`
 - **示例**：
   - "创建一份关于太阳系主题的幻灯片"
   - "研究该公司最新财报并生成财务分析 PPT"

 ### 11.4 PDF

 - **功能**：读取、创建、检查和验证 PDF
 - **触发词**：`pdf`, `PDF`
 - **示例**：
   - "读取 C:\contract.pdf 并提取关键条款"
   - "将这份报告生成为 PDF"

 ### 11.5 Template Creator（模板创建器）

 - **功能**：把 DOCX/PPTX/XLSX 文件转化为可复用的个人模板技能
 - **触发词**：`template`, `artifact template`, `personal template`
 - **示例**：
   - "从这份文档创建个人模板"
   - "更新我的个人文档模板"

 ### 11.6 HyperFrames by HeyGen（视频制作）

 - **功能**：用 HTML + CSS + GSAP 编写视频作品
 - **触发词**：`hyperframes`, `video`, `render`, `animation`, `mp4`
 - **核心命令**：
   - `hyperframes init my-video` - 初始化项目
   - `hyperframes preview` - 本地预览
   - `hyperframes render` - 导出 MP4
   - `hyperframes transcribe` - 语音转文字
   - `hyperframes tts` - 文字转语音
   - `hyperframes add <block-name>` - 安装注册表模块
 - **内置调色板**：Bold, Clean, Dark, Jewel, Mono, Natural, Neon, Pastel, Warm

 ### 11.7 插件快速参考

 | 插件 | 核心能力 | 适用场景 |
 |---|---|---|
 | Documents | DOCX 创建/编辑 | 报告、备忘录、文章 |
 | Spreadsheets | XLSX/CSV 分析 | 财务分析、数据可视化 |
 | Presentations | PPTX 制作 | 演示文稿、PPT 模板 |
 | PDF | PDF 读写验证 | 合同、文档归档 |
 | Template Creator | 模板技能创建 | 复用文档/表格/PPT 模板 |
 | HyperFrames | HTML 视频制作 | 宣传片、字幕、网站转视频 |

 ---

 ## 12. 插件管理与开发

 ### 12.1 插件管理命令

 ```bash
 # 查看已安装插件
 codex plugin list

 # 查看可用市场
 codex plugin marketplace list

 # 添加市场源
 codex plugin marketplace add <source>

 # 安装插件
 codex plugin add <plugin-name>@<marketplace>

 # 卸载插件
 codex plugin remove <plugin-name>

 # 升级市场快照
 codex plugin marketplace upgrade
 ```

 ### 12.2 插件缓存路径

 所有插件缓存在：

 ```
 C:\Users\Administrator\.codex\plugins\cache\
 ├── openai-api-curated/
 │   └── hyperframes/
 ├── openai-curated/
 │   └── hyperframes/
 └── openai-primary-runtime/
     ├── documents/
     ├── pdf/
     ├── presentations/
     ├── spreadsheets/
     └── template-creator/
 ```

 每个插件目录通常包含：

 - `.codex-plugin/plugin.json` - 插件元数据
 - `skills/` - 技能定义（`SKILL.md` + 参考资料）
 - `README.md` - 使用说明
 - `assets/` - 图标和 logo

 ### 12.3 自己开发插件

 如果要写一个可分享的插件，至少需要：

 1. `.codex-plugin/plugin.json` 作为入口清单
 2. `skills/<skill-name>/SKILL.md` 定义具体工作流
 3. 可选：`commands/`、`tools/`、`mcp/`、`hooks/`、`assets/` 等

 本地开发完成后，可以用 `codex plugin add <path>` 或发布到市场安装。

 ---

 ## 13. 一句话总结

 **Codex = 共享 workspace 的 GPT-5 coding agent。**

 日常用 `codex -C 项目路径`；项目规矩写 `AGENTS.md`；复杂任务用 Plan 模式 + `create_goal`；重复工作流封装成 `SKILL.md` 或插件；文档/表格/PPT/PDF/视频交给已安装插件处理。

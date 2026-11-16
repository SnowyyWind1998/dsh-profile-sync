# DSH 已安装插件与技能清单

> 生成时间：2026-11-16
> DSH 版本：**0.2.2-rc.3**
> Profile：`desktop`（`C:\Users\10480\.dsh\profiles\desktop`）
> 本清单已剔除：`billion-context`、`grilling`、`grill-me`（详见文末变更记录）

---

## 一、插件（Plugin Bundles）

### 1.1 已启用（共 13 个）

| # | 名称 | 版本 | 来源 | 说明 |
|---|---|---|---|---|
| 1 | `@deepseek-ai/dsh-base` | `0.2.2-rc.3` | 随安装包 | 核心层：会话、工具、沙箱、权限、子代理、AgentTeams 等全部基础能力 |
| 2 | `@deepseek-ai/dsh-web-app` | `0.2.2-rc.3` | 随安装包 | Web/桌面界面层：聊天、侧栏、设置、Office 工具、工作区 |
| 3 | `dsh-background-by-model` | `0.12.4` | npm `^0.12.4` | 按模型切换背景图，含布局/透明度/亮度/模糊 |
| 4 | `dsh-context` | `0.84.1` | npm `^0.84.1` | 上下文洞察与看板（`/context`） |
| 5 | `dshmarket` | `1.73.19` | npm `^1.73.19` | 可视化插件市场 |
| 6 | `dsh-better-sidebar` | `0.32.1` | npm `^0.32.1` | 右栏增强：文件树/编辑器/变更/任务/侧聊，可注册侧栏页签 |
| 7 | `@local/hide-native-stats` | `1.0.0` | 本地 `link:` | 隐藏输入框原生统计条，只保留一处用量读数 |
| 8 | `dsh-ego-browser` | `0.9.14` | npm `^0.9.14` | Agent 浏览器，34 个 `ego_*` 工具 + 侧栏实时观察窗 |
| 9 | `dsh-windows-mcp` | `0.2.10` | npm `0.2.10` | Windows 桌面自动化（经 MCP 桥接 CursorTouch/Windows-MCP） |
| 10 | `@linxin666/dsh-client-ui-skill-explorer` | `0.4.18` | npm `0.4.18` | 技能中心面板：按来源浏览、启停、新建、删除 |
| 11 | `dsh-soul` | `2.1.0` | 本地 `file:` tarball | 记忆骨架与图谱压缩（soul_recall / soul_expand） |
| 12 | `@nanmicoder/dsh-agent-teams` | `0.1.30` | npm `0.1.30` | AgentTeams 多智能体团队协作 |
| 13 | `dsh-cost-meter` | `1.9.65` | npm `1.9.65` | 会话费用统计、170+ 模型价格、Coding Plan 额度查询 |

### 1.2 已安装但未启用（1 个）

| 名称 | 版本 | 状态 | 说明 |
|---|---|---|---|
| `@deepseek-ai/dsh-experimental-plugin-market-bundle` | `0.2.1-alpha.4` | 在 `dependencies`，未写入 `bundles` | 官方的实验性插件市场：从自定义插件索引浏览安装 bundle |

> 说明：该包虽在依赖中，但不在 profile 的 `dsh.profile.bundles` 列表里，因此不会被加载。

---

## 二、技能（Skills）

技能来自技能库 `C:\Users\10480\.skills-manager\skills`，通过符号链接部署到各 agent 的技能目录。技能没有 semver 版本号，下表用**上游 commit 短 SHA** 标识版本。

### 2.1 用户技能库（共 9 个）

| 名称 | 版本（commit） | 来源 | 部署到 |
|---|---|---|---|
| `defuddle` | `398127` | `obsidianmd/obsidian-skills` → `plugins/obsidian/skills/defuddle` | DSH / Kimi / WorkBuddy |
| `find-skills` | `b716f9` | `vercel-labs/skills` → `skills/find-skills` | DSH / Kimi / WorkBuddy |
| `json-canvas` | `398127` | `obsidianmd/obsidian-skills` → `plugins/obsidian/skills/json-canvas` | DSH / Kimi / WorkBuddy |
| `knap` | `398127` | `obsidianmd/obsidian-skills` → `plugins/obsidian/skills/knap` | DSH / Kimi / WorkBuddy |
| `obsidian-bases` | `398127` | `obsidianmd/obsidian-skills` → `plugins/obsidian/skills/obsidian-bases` | DSH / Kimi / WorkBuddy |
| `obsidian-cli` | `398127` | `obsidianmd/obsidian-skills` → `plugins/obsidian/skills/obsidian-cli` | DSH / Kimi / WorkBuddy |
| `obsidian-headless` | `398127` | `obsidianmd/obsidian-skills` → `plugins/obsidian/skills/obsidian-headless` | DSH / Kimi / WorkBuddy |
| `obsidian-markdown` | `398127` | `obsidianmd/obsidian-skills` → `plugins/obsidian/skills/obsidian-markdown` | DSH / Kimi / WorkBuddy |
| `manage-skills` | `f3748` | `git` → `github.com/xingkongliang/skills-manager` → `skills/manage-skills` | 仅 WorkBuddy |

**实际部署状态**：`~/.dsh/skills` 与 `~/.kimi-code/skills` 各 8 个（`manage-skills` 不在其中）；`~/.workbuddy/skills` 9 个。即本会话模型可见的用户技能为 **8 个**。

### 2.2 随包内置技能（6 个，版本随 DSH `0.2.2-rc.3`）

| 名称 | 来源模块 |
|---|---|
| `dsh-doc` | `@deepseek-ai/dsh-agent-preset/skills/dsh-doc` |
| `diagnose-windows-sandbox-acl` | `@deepseek-ai/dsh-sandbox-windows-acl/assets` |
| `office` | `@deepseek-ai/dsh-skill-office/assets` |
| `office-docx` | 同上 |
| `office-pptx` | 同上 |
| `office-xlsx` | 同上 |

> `dsh-ego-browser` 另自带 `ego-browser` 技能（`node_modules/dsh-ego-browser/runtime/skills/ego-browser/SKILL.md`），仅供其内部 agent 使用，不计入本表。

### 2.3 合计

- 技能库总数：**9**
- 本会话模型可见技能：**14** = 用户技能 8（`manage-skills` 未部署到 DSH）+ 内置技能 6

---

## 三、环境信息

| 项 | 值 |
|---|---|
| DSH 安装路径 | `C:\Users\10480\AppData\Local\Programs\DeepSeek Harness` |
| Profile 目录 | `C:\Users\10480\.dsh\profiles\desktop` |
| 插件依赖清单 | `C:\Users\10480\.dsh\profiles\desktop\package.json` |
| 配置覆盖 | `C:\Users\10480\.dsh\profiles\desktop\cordis.patch.yml` |
| 技能库 | `C:\Users\10480\.skills-manager`（CLI：`bin\skills-manager-cli.exe`） |
| 部署目标 | `~/.dsh/skills`、`~/.kimi-code/skills`、`~/.workbuddy/skills` |
| Node / pnpm / git | v26.13.1 / `pnpm.ps1` / `C:\Program Files\Git\cmd\git.exe` |

### 关键配置（`cordis.patch.yml`）

- 默认模型：`deepseek-account/deepseek-flash`
- 主题：`light`
- 会话内设置页：`ui-settings.enabled = false`（关闭）
- 额外 provider：`kimi-coding`（`apiKeyEnv: KIMI_CODING_API_KEY`）
- 右栏页签顺序与隐藏项：`better-sidebar.guideOrder` / `guideHidden`

---

## 四、变更记录（2026-11-16）

| 对象 | 类型 | 操作 | 结果 |
|---|---|---|---|
| `billion-context` `0.1.214` | 插件 bundle | 移出 `dsh.profile.bundles` 并停用 | 已完成，**需重启 DSH 生效**；npm 包仍在 `node_modules` 与 `dependencies` 中 |
| `grilling` | 技能 | 从技能库删除并撤下三端部署 | 已完成（库、`~/.dsh`、`~/.kimi-code`、`~/.workbuddy` 均已清除） |
| `grill-me` | 技能 | 同上 | 已完成 |

### 后续可选

- 彻底移除 `billion-context` 的 npm 包：重启 DSH 后执行 `plugin_manager(action:"remove_bundle", target:"billion-context")`，或在设置 → 插件中卸载（当前进程仍加载着它，立即卸载会报 `bundle-in-use`）。

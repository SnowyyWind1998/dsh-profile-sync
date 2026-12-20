# dsh-profile-sync

把多台电脑上的 **DSH 插件 + 配置 + skills** 统一存放在一个仓库里，用于新机器复现与跨机同步。

> **不含**任何 token / API key / 会话数据 / node_modules。
> 基线来源与版本记录以 [manifest.json](manifest.json) 为准；内置 `@deepseek-ai/*` 插件版本跟随目标机 DSH 的实际安装版本。

## 新电脑：只复制这段提示词

把下面整段复制给新电脑上的 DSH：

~~~text
请帮我把 GitHub 仓库 https://github.com/SnowyyWind1998/dsh-profile-sync 中的 DSH profile 完整恢复到这台电脑。

仓库内容：profile/（package.json、pnpm-lock.yaml、pnpm-workspace.yaml、cordis.patch.yml）、skills/、plugins/（本地 link 插件源码）、tarballs/（本地 tarball 依赖）。内置 @deepseek-ai/* 插件以本机 DSH 安装版本为准，不要按仓库里记录的旧版本号降级。

请按以下步骤执行：
1. 确认本机 DSH 已安装并能启动；取得实际 DSH 版本（cordis_inspect 的 Runtime.getVersion 或 dsh --version）和 profile 目录（macOS/Linux 通常 ~/.dsh/profiles/desktop，Windows 通常 %USERPROFILE%\.dsh\profiles\desktop）。
2. 克隆仓库，先读 README.md、manifest.json、profile/package.json、profile/pnpm-workspace.yaml、profile/cordis.patch.yml、scripts/ 和 inventory.md。
3. 备份当前 profile 中会被覆盖的 package.json、pnpm-lock.yaml、pnpm-workspace.yaml、cordis.patch.yml 为 *.bak-<时间戳>。
4. 恢复文件：
   - 把仓库 plugins/* 复制到 ~/.dsh/local-plugins/，tarballs/* 复制到 ~/.dsh/tarballs/。
   - 渲染 profile/ 文件写入当前 profile 目录：把 __HOME__ 替换为当前用户 home；package.json 和 pnpm-lock.yaml 里指向 __HOME__/Documents/deepseek-harness/default-workspace/plugins/... 的 link 路径改为当前机的 ~/.dsh/local-plugins/...。
   - 在 profile 目录执行 pnpm install（没有 pnpm 先安装；不要用 --frozen-lockfile，路径或版本变化时让 pnpm 更新锁文件）。
   - 把仓库 skills/* 部署到 ~/.dsh/skills/，已存在的同名目录先备份为 .old-<时间戳>。
5. 版本与平台适配（必须做）：
   - 内置 bundle（@deepseek-ai/dsh-base、dsh-web-app、dsh-desktop-host 等）以本机 DSH 实际提供的版本为准，不要安装仓库里的旧内置包。
   - 安装第三方插件后，逐个检查 node_modules/<插件>/package.json 中的 dsh.engines.dsh 和 peerDependencies['@deepseek-ai/dsh']。与当前 DSH 不兼容时，优先升级 DSH，或从 npm 选一个与当前 DSH 兼容的最新版本（保持插件名不变）；不要强行启用不兼容版本。若升级/换版本，记录最终实际版本。
   - 平台专用：dsh-windows-mcp 只在 Windows 启用且需要 Windows-MCP toolchain；dsh-plugin-screenshot-tool 只在 macOS 启用。非对应平台从 profile/package.json 的 dependencies 与 dsh.profile.bundles 中移除，并删除 cordis.patch.yml 中只在 Windows 使用的 windows-mcp bridge 配置段。
   - 需要额外前置条件的插件（如 gh CLI、KIMI_CODING_API_KEY、Windows-MCP toolchain 等）若暂不具备，先跳过并在结果中明确说明；保留本机已有的登录与凭据，绝不把 token/API key 写入仓库。
6. 重启 DSH，确认启用的 bundle 已加载并抽查关键插件；报告恢复了哪些插件/技能、哪些因平台或版本原因跳过、还需要我手工配置什么。
7. 如为兼容本机 DSH 升级或更换了插件版本，按 README 中的“同步回仓库提示词”把实际版本与 DSH 版本同步回仓库；本机有推送权限就提交推送，没有就列出改动让我处理。
~~~

> 这段提示词不写死插件清单和版本，而是读取仓库里的 `manifest.json`、`profile/` 与 `skills/`；仓库更新后仍然适用。
> 维护仓库时，如果目录结构或恢复流程发生变化，请同步更新这一段提示词。

## 版本策略（插件跟随 DSH 实际版本）

- **内置插件**（`@deepseek-ai/*`，如 `dsh-base`、`dsh-web-app`）由目标机的 DSH 安装包提供，仓库不锁定它们；README/manifest 中出现的版本只是最近一次同步记录。
- **第三方插件**：`profile/package.json` + `profile/pnpm-lock.yaml` 记录最近一次同步时实际安装的版本；`manifest.json` 的 `exportedAt` / `exportedFrom` / `updatedAt` / `updatedFrom` 记录导出或更新时的 DSH 版本。
- **恢复以目标机实际 DSH 版本为准**：每个插件包里的 `dsh.engines.dsh`（以及 `peerDependencies['@deepseek-ai/dsh']`）决定兼容性。恢复提示词会检查并按目标机 DSH 版本选用兼容版本，再把实际版本写回仓库。
- **DSH 升级或插件变化后**：用下面的“同步回仓库提示词”从本机实际安装状态更新仓库，不要手改版本号。
- **当前最低要求**：DSH `>= 0.3.0-rc.4`（新增的 `@linxin666/dsh-ssh@0.4.32` 要求）。仓库中部分第三方插件条目仍是 0.2.2 基线的版本记录，在 0.3.x 上会被 `dsh.engines.dsh` 检查拦下；恢复提示词会按目标机 DSH 版本升级到兼容版本。

## 目录结构

```
profile/
  package.json          profile 依赖与 dsh.profile.bundles 清单
  pnpm-lock.yaml        锁文件（保证版本可复现）
  pnpm-workspace.yaml   pnpm 配置（nodeLinker: hoisted 等）
  cordis.patch.yml      配置覆盖层：默认模型、主题、provider、侧栏布局…
skills/                 8 个用户技能（真实文件，已解引用符号链接）
plugins/                本地 link 插件源码（@local/hide-native-stats）
tarballs/               本地 tarball 依赖（dsh-soul-2.1.0.tgz）
manifest.json           机器可读清单：bundle/版本/来源、skills 上游与 commit、排除项
inventory.md            人类可读清单（含来源与说明）
scripts/
  setup.ps1             在新机器应用本仓库（Windows PowerShell）
  export.ps1            从本机反向导出（增量同步）
  check.ps1             只读对比，报告差异
```

仓库里的路径都用 `__HOME__` 占位符，`setup.ps1` 会替换成目标机的 `%USERPROFILE%`，
因此不同用户名 / 不同机器路径都能复现。

## 新机器：PowerShell 脚本方式（Windows）

```powershell
git clone https://github.com/SnowyyWind1998/dsh-profile-sync.git
cd dsh-profile-sync
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

> 本机 PowerShell 执行策略是 `Restricted`，脚本未签名，所以必须带 `-ExecutionPolicy Bypass`
> （只对这一次调用生效，不修改系统设置）。PowerShell 7 可用 `pwsh -File` 代替。

脚本做的事：

1. 备份目标机将被覆盖的 `package.json` / `cordis.patch.yml`（`*.bak-<时间戳>`）
2. 把 `plugins/` 复制到 `~/.dsh/local-plugins/`，`tarballs/` 复制到 `~/.dsh/tarballs/`
3. 渲染 `__HOME__` 后写入 `~/.dsh/profiles/desktop/`
4. 在 profile 目录执行 `pnpm install`（需先 `npm i -g pnpm`）
5. 部署 `skills/*` 到 `~/.dsh/skills/`（已存在的会改名为 `.old-<时间戳>`）

**然后重启 DSH。** 常用参数：`-SkipInstall`（只放配置不装依赖）、`-Force`（skills 直接覆盖不备份）。

## 本机改了插件 / skills 后怎么同步回去

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\export.ps1   # 覆盖仓库中的 profile/ skills/ 并刷新 manifest
git add -A; git commit -m "sync: 新增 xxx 插件"; git push
```

想先看看差多少：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\check.ps1
```

> 注意：`export.ps1` 是全量覆盖，会把仓库变成当前机器的快照，可能丢掉仅其它平台安装的插件（例如 Windows 专用的 `dsh-windows-mcp`）。多平台混用时，优先使用下面的同步提示词，按“合并 + 版本跟随”的方式更新。

### 同步回仓库提示词（任意系统，升级 DSH 或插件变化后使用）

~~~text
请把当前这台电脑的 DSH 实际配置同步回仓库 https://github.com/SnowyyWind1998/dsh-profile-sync。

1. 取得本机实际 DSH 版本和 profile 目录，读取 profile 的 package.json、pnpm-lock.yaml、pnpm-workspace.yaml、cordis.patch.yml。
2. 将本机绝对路径规范成 __HOME__ 后写入仓库 profile/（不要写入真实用户名、token、API key；注意保留 pnpm-lock.yaml 中相对路径结构）。
3. 按本机实际安装版本更新 profile/package.json 与 pnpm-lock.yaml；更新 manifest.json 的 exportedAt、exportedFrom、updatedAt、updatedFrom 和 bundles.enabled（内置 @deepseek-ai/* 的版本记录当前实际值，并标注跟随 DSH）；同步 README.md 的插件表、数量和版本/平台说明。
4. 同步本地 link 插件源码到 plugins/、tarball 到 tarballs/、~/.dsh/skills 到 skills/（解析符号链接，复制真实文件）。不要同步 node_modules、sessions、attachments、storages、.credentials.yaml、.env 或任何密钥。
5. 合并而不是整机覆盖：本机已安装的插件更新版本；本机未安装但属于其它平台的插件（如 Windows 专用）保留在清单中并标注平台；只有明确卸载/停用的插件才从清单移除。
6. 检查 git diff，确认无误后 commit 并 push；如果没有推送权限就列出改动。若仓库结构或恢复流程有变化，同时更新 README 的“新电脑：只复制这段提示词”段落。
~~~

## 已同步的插件（16 个启用）

表中版本是仓库最近一次记录；`@deepseek-ai/*` 的版本随目标机 DSH 实际安装版本变化。

| 插件 | 版本 | 来源 | 备注 |
|---|---|---|---|
| `@deepseek-ai/dsh-base` | 随 DSH | 内置 | 核心层 |
| `@deepseek-ai/dsh-web-app` | 随 DSH | 内置 | Web/桌面界面层 |
| `dsh-background-by-model` | 0.12.4 | npm | 按模型切换背景 |
| `dsh-context` | 0.84.1 | npm | 上下文看板 |
| `dshmarket` | 1.73.19 | npm | 可视化插件市场 |
| `dsh-better-sidebar` | 0.32.1 | npm | 侧栏增强 |
| `@local/hide-native-stats` | 1.0.0 | 本地 link（源码在 `plugins/`） | 隐藏原生统计条 |
| `dsh-ego-browser` | 0.9.14 | npm | Agent 浏览器 |
| `dsh-windows-mcp` | 0.2.10 | npm | 仅 Windows；需 Windows-MCP toolchain |
| `@linxin666/dsh-client-ui-skill-explorer` | 0.4.18 | npm | 技能中心面板 |
| `dsh-soul` | 2.1.0 | 本地 tarball（`tarballs/`） | 记忆功能 |
| `@nanmicoder/dsh-agent-teams` | 0.1.30 | npm | AgentTeams 多智能体协作 |
| `dsh-cost-meter` | 1.9.65 | npm | 费用统计 |
| `@perrylink/dsh-github` | 0.7.34 | npm | GitHub 集成（凭据走 gh CLI） |
| `@linxin666/dsh-ssh` | 0.4.32 | npm | 需要 DSH `>= 0.3.0-rc.4` |
| `dsh-plugin-screenshot-tool` | 1.0.2 | npm | 仅 macOS（原生区域截图） |

停用未卸载：`billion-context@0.1.215`、`@deepseek-ai/dsh-experimental-plugin-market-bundle@0.2.1-alpha.4`（仅在 dependencies，未启用）。

## 已同步的 skills（8 个）

`defuddle` `find-skills` `json-canvas` `knap` `obsidian-bases` `obsidian-cli` `obsidian-headless` `obsidian-markdown`

上游与 commit 见 `manifest.json`；`manage-skills` 只部署在 WorkBuddy，未纳入。
随 DSH 版本自带的内置技能（`dsh-doc`、`office*`、`diagnose-windows-sandbox-acl`）不需要同步。

## 重要说明

- `cordis.patch.yml` 是**整层覆盖**，不是合并。目标机若有自定义配置，先拿 `*.bak-*` 对比再手工合。
- 不是所有机器都需要启用全部插件：`dsh-windows-mcp` 仅 Windows、`dsh-plugin-screenshot-tool` 仅 macOS；恢复提示词会按平台处理。
- 本仓库只描述“插件与配置”，**不搬运凭据**。每台机器需要各自配置：
  - DeepSeek 账号登录（`ui-settings-account` 走应用内登录）
  - `KIMI_CODING_API_KEY` 等环境变量（见 `cordis.patch.yml` 的 `apiKeyEnv` 引用）
  - GitHub：装 `gh` 后 `gh auth login --web`，或配置 DSH 的 GitHub MCP 凭据
- `dsh-windows-mcp` 的 bridge 配置含本机绝对路径（`__HOME__` 占位），且需要目标机先安装 Windows-MCP toolchain；未装时该行会启动失败，可自行禁用。
- DSH 版本跨大版本时，第三方插件要按各自的 `dsh.engines.dsh` 选择兼容版本；`@deepseek-ai/*` 内置包始终跟随目标机 DSH，不要用仓库里的旧版本号降级。升级 DSH 后请用“同步回仓库提示词”重建最新基线。
